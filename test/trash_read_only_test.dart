// test/trash_read_only_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/l10n/app_localizations.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/ui/screens/memo_detail_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A note opened from the trash is shown read-only: the editor controls are
/// gone and the options menu only restores it or deletes it for good.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a note opened from the trash cannot be edited', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late AppDatabase db;
    late MemoProvider provider;
    late Memo memo;

    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.now().toUtc();
      memo = Memo(
        uuid: 'memo-trash',
        title: 'Na lixeira',
        createdAt: now,
        updatedAt: now,
        isSynced: true,
        colorIndex: 0,
        bgImageIndex: -1,
        imageAttachments: '[]',
        audioAttachments: '[]',
        linkAttachments: '[]',
        isArchived: false,
        isDeleted: true,
        isPinned: false,
        sortIndex: 0,
      );
      await db.saveMemoWithBlocks(memo, [
        Block(
          id: 0,
          uuid: 'body-block',
          memoUuid: memo.uuid,
          type: BlockType.text,
          content: const {'text': 'corpo da nota'},
          sortOrder: 0,
          isDeleted: false,
        ),
      ], writeSyncBookkeeping: true);
      provider = MemoProvider(db);
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: db),
          ChangeNotifierProvider<MemoProvider>.value(value: provider),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MemoDetailScreen(memo: memo, fromTrash: true),
        ),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(find.text('corpo da nota'), findsWidgets);

    // The editing controls are not on screen.
    expect(find.byIcon(Icons.add_box_outlined), findsNothing);
    expect(find.byIcon(Icons.palette_outlined), findsNothing);
    expect(find.byIcon(Icons.push_pin_outlined), findsNothing);
    expect(find.byIcon(Icons.archive_outlined), findsNothing);
    expect(find.byIcon(Icons.undo), findsNothing);

    // Every field refuses to change the note.
    final fields = tester.widgetList<EditableText>(find.byType(EditableText));
    expect(fields, isNotEmpty);
    expect(fields.every((f) => f.readOnly), isTrue);

    // The options menu is the trash one.
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(find.text('Restore'), findsOneWidget);
    expect(find.text('Delete permanently'), findsOneWidget);
    expect(find.text('Find in note'), findsNothing);
    expect(find.text('Send'), findsNothing);
    expect(find.text('Make a copy'), findsNothing);
  });
}
