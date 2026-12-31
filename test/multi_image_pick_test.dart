// test/multi_image_pick_test.dart

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kmemo/database/database.dart';
import 'package:kmemo/l10n/app_localizations.dart';
import 'package:kmemo/models/attachment_paths.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/services/image_attachment_service.dart';
import 'package:kmemo/services/media_picker.dart';
import 'package:kmemo/ui/screens/memo_detail_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePicker extends MediaPicker {
  _FakePicker(this.paths);

  final List<String> paths;

  @override
  bool get supportsCamera => false;

  @override
  Future<List<String>> pick(ImageSourceKind source) async => paths;
}

Future<String> _writeJpeg(Directory dir, String name) async {
  final image = img.Image(width: 40, height: 30);
  img.fill(image, color: img.ColorRgb8(180, 40, 40));
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(img.encodeJpg(image, quality: 90));
  return file.path;
}

/// Lets real IO and image decoding run, then rebuilds the widget tree, until
/// [finder] matches.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 200; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('not found: $finder');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('several picked images are imported with one resize answer', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      // Any image is larger than this, so the batch always asks.
      'image_max_side': 20,
      'image_resize_mode': 'ask',
    });
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final dir = await tester.runAsync(
      () => Directory.systemTemp.createTemp('kmemo_multi_pick'),
    );
    addTearDown(() => dir!.delete(recursive: true));
    final first = await tester.runAsync(() => _writeJpeg(dir!, 'a.jpg'));
    final second = await tester.runAsync(() => _writeJpeg(dir!, 'b.jpg'));

    late AppDatabase db;
    late MemoProvider provider;
    late ThemeProvider themeProvider;
    late ImageAttachmentService images;
    late Memo memo;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.now().toUtc();
      memo = Memo(
        uuid: 'memo-batch',
        title: 'Lote',
        createdAt: now,
        updatedAt: now,
        isSynced: false,
        colorIndex: 0,
        bgImageIndex: -1,
        imageAttachments: '[]',
        audioAttachments: '[]',
        linkAttachments: '[]',
        isArchived: false,
        isDeleted: false,
        isPinned: false,
        sortIndex: 0,
      );
      await db.saveMemoWithBlocks(memo, [
        Block(
          id: 0,
          uuid: 'body',
          memoUuid: memo.uuid,
          type: BlockType.text,
          content: const {'text': 'texto'},
          sortOrder: 0,
          isDeleted: false,
        ),
      ], writeSyncBookkeeping: true);
      provider = MemoProvider(db);
      themeProvider = ThemeProvider();
      images = ImageAttachmentService(baseDir: dir!.path);
    });
    addTearDown(() async {
      provider.dispose();
      themeProvider.dispose();
      await db.close();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: db),
          ChangeNotifierProvider<MemoProvider>.value(value: provider),
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MemoDetailScreen(
            memo: memo,
            mediaPicker: _FakePicker([first!, second!]),
            imageAttachmentService: images,
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    // Gallery, with both files.
    await tester.tap(find.byIcon(Icons.add_box_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Add link'), findsOneWidget);
    await tester.tap(find.text('Add images from the gallery'));
    await tester.pump();

    // One dialog for the selection, not one per image.
    await _waitFor(tester, find.text('Large images'));
    expect(find.text('Resize'), findsOneWidget);
    await tester.tap(find.text('Resize'));
    await tester.pump();

    // Both images land in the note, resized to the configured side.
    late List<String> stored;
    for (var i = 0; i < 200; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      final row = await tester.runAsync(
        () => (db.select(
          db.memos,
        )..where((t) => t.uuid.equals(memo.uuid))).getSingle(),
      );
      stored = attachmentPathsFromJson(row!.imageAttachments);
      if (stored.length == 2) break;
    }
    expect(stored, hasLength(2));
    for (final path in stored) {
      final absolute = images.resolve(path);
      expect(File(absolute).existsSync(), isTrue);
      final probe = await tester.runAsync(() => images.probe(absolute));
      expect(probe!.width, lessThanOrEqualTo(20));
    }
  });

  testWidgets('an image added to a checklist note survives reopening', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final dir = await tester.runAsync(
      () => Directory.systemTemp.createTemp('kmemo_checklist_image'),
    );
    addTearDown(() => dir!.delete(recursive: true));
    final imagePath = await tester.runAsync(
      () => _writeJpeg(dir!, 'checklist.jpg'),
    );

    late AppDatabase db;
    late MemoProvider provider;
    late ThemeProvider themeProvider;
    late ImageAttachmentService images;
    late Memo memo;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.now().toUtc();
      memo = Memo(
        uuid: 'memo-checklist-image',
        title: 'Lista',
        createdAt: now,
        updatedAt: now,
        isSynced: false,
        colorIndex: 0,
        bgImageIndex: -1,
        imageAttachments: '[]',
        audioAttachments: '[]',
        linkAttachments: '[]',
        isArchived: false,
        isDeleted: false,
        isPinned: false,
        sortIndex: 0,
      );
      await db.saveMemoWithBlocks(memo, [
        Block(
          id: 0,
          uuid: 'checklist-item',
          memoUuid: memo.uuid,
          type: BlockType.checklist,
          content: const {'text': 'tarefa', 'checked': false},
          sortOrder: 0,
          isDeleted: false,
        ),
      ], writeSyncBookkeeping: true);
      provider = MemoProvider(db);
      themeProvider = ThemeProvider();
      images = ImageAttachmentService(baseDir: dir!.path);
    });
    addTearDown(() async {
      provider.dispose();
      themeProvider.dispose();
      await db.close();
    });

    Future<void> pumpEditor(Memo current) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<AppDatabase>.value(value: db),
            ChangeNotifierProvider<MemoProvider>.value(value: provider),
            ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MemoDetailScreen(
              memo: current,
              mediaPicker: _FakePicker([imagePath!]),
              imageAttachmentService: images,
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
    }

    await pumpEditor(memo);

    await tester.tap(find.byIcon(Icons.add_box_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Add link'), findsNothing);
    await tester.tap(find.text('Add images from the gallery'));
    await tester.pump();

    late Memo storedRow;
    for (var i = 0; i < 200; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
      storedRow = (await tester.runAsync(
        () => (db.select(
          db.memos,
        )..where((t) => t.uuid.equals(memo.uuid))).getSingle(),
      ))!;
      if (attachmentPathsFromJson(storedRow.imageAttachments).isNotEmpty) {
        break;
      }
    }
    expect(attachmentPathsFromJson(storedRow.imageAttachments), hasLength(1));

    // Leave the editor and open the stored note again.
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await pumpEditor(storedRow);

    expect(find.byType(Image), findsWidgets);
  });
}
