// test/memo_card_images_test.dart

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kmemo/database/database.dart';
import 'package:kmemo/l10n/app_localizations.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/services/image_attachment_service.dart';
import 'package:kmemo/ui/widgets/memo_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _jpeg() {
  final image = img.Image(width: 40, height: 40);
  img.fill(image, color: img.ColorRgb8(120, 90, 60));
  return Uint8List.fromList(img.encodeJpg(image, quality: 80));
}

Memo _memo(String uuid, List<String> images) => Memo(
  uuid: uuid,
  title: 'Teste',
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
  isSynced: true,
  colorIndex: 0,
  bgImageIndex: -1,
  imageAttachments: jsonEncode(images),
  audioAttachments: '[]',
  linkAttachments: '[]',
  isArchived: false,
  isDeleted: false,
  isPinned: false,
  sortIndex: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late AppDatabase db;
  late MemoProvider provider;
  late ImageAttachmentService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = await Directory.systemTemp.createTemp('kmemo_card_images');
    ImageAttachmentService.sharedBaseDir = dir.path;
    service = ImageAttachmentService(baseDir: dir.path);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    provider = MemoProvider(db);
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    ImageAttachmentService.sharedBaseDir = null;
    await dir.delete(recursive: true);
  });

  /// Stores a real file and thumbnail, so the card finds both.
  /// Writes a file and its thumbnail without decoding anything.
  ///
  /// The card only needs them to exist; `storeDownloaded` would decode the
  /// image, and the image codec does not complete inside the fake async zone
  /// of a widget test.
  Future<String> photo(String memoUuid, int index) async {
    final path = 'attachments/$memoUuid/p$index.jpg';
    final full = File(service.resolve(path));
    full.parent.createSync(recursive: true);
    full.writeAsBytesSync(_jpeg());
    File(service.thumbnailPath(path)).writeAsBytesSync(_jpeg());
    return path;
  }

  Future<void> pumpCard(WidgetTester tester, Memo memo) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MemoProvider>.value(value: provider),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 400,
                child: MemoCard(
                  memo: memo,
                  isSelected: false,
                  onTap: () {},
                  onLongPress: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('a note without images has no strip', (tester) async {
    await pumpCard(tester, _memo('m0', []));
    expect(find.byType(Image), findsNothing);
    expect(find.text('Teste'), findsOneWidget);
  });

  testWidgets('one image fills the card width', (tester) async {
    final path = await photo('m1', 1);
    await pumpCard(tester, _memo('m1', [path]));

    final image = find.byType(Image);
    expect(image, findsOneWidget);
    final size = tester.getSize(image);
    // The card keeps a 2 dp side margin and a 1 dp border.
    expect(size.width, closeTo(394, 3));
    expect(size.height, 160);
  });

  testWidgets('four images share the strip in equal tiles', (tester) async {
    final paths = [for (var i = 0; i < 4; i++) await photo('m2', i)];
    await pumpCard(tester, _memo('m2', paths));

    final images = find.byType(Image);
    expect(images, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      final size = tester.getSize(images.at(i));
      expect(size.width, closeTo(98.5, 1));
      expect(size.height, 84);
    }
    expect(find.textContaining('+'), findsNothing);
  });

  testWidgets('more than four images show a +N on the last tile', (
    tester,
  ) async {
    final paths = [for (var i = 0; i < 6; i++) await photo('m3', i)];
    await pumpCard(tester, _memo('m3', paths));

    expect(find.byType(Image), findsNWidgets(4));
    expect(find.text('+2'), findsOneWidget);
  });

  testWidgets('a missing file keeps a placeholder tile', (tester) async {
    final stored = await photo('m4', 1);
    await pumpCard(tester, _memo('m4', [stored, 'attachments/m4/gone.jpg']));

    // One real image, one placeholder, and the strip keeps two slots.
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
