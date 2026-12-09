// test/archive_undo_test.dart

import 'package:drift/drift.dart' show driftRuntimeOptions;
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

/// Archiving from the editor closes the note, so the undo has to live in the
/// bar at the bottom of the list that appears afterwards. An archived note
/// shows the unarchive action in the same slot, and that one is undone the
/// same way.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Each test opens its own in-memory database.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<({AppDatabase db, Memo memo})> openEditor(
    WidgetTester tester, {
    required bool archived,
    String? barBefore,
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    late AppDatabase db;
    late Memo memo;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final now = DateTime.now().toUtc();
      memo = Memo(
        uuid: archived ? 'memo-archived' : 'memo-active',
        title: archived ? 'Nota arquivada' : 'Nota ativa',
        createdAt: now,
        updatedAt: now,
        isSynced: true,
        colorIndex: 0,
        bgImageIndex: -1,
        imageAttachments: '[]',
        audioAttachments: '[]',
        linkAttachments: '[]',
        isArchived: archived,
        isDeleted: false,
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
    });
    final provider = MemoProvider(db);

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
          home: const Scaffold(body: Center(child: Text('lista de notas'))),
        ),
      ),
    );

    // A bar left on the list by an archive or an unarchive, if the test wants
    // to check that it does not follow the user into the note.
    if (barBefore != null) {
      ScaffoldMessenger.of(
        tester.element(find.text('lista de notas')),
      ).showSnackBar(
        SnackBar(
          content: Text(barBefore),
          duration: const Duration(minutes: 5),
        ),
      );
      await tester.pump();
      expect(find.text(barBefore), findsOneWidget);
    }

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(builder: (_) => MemoDetailScreen(memo: memo)),
        );
    // The editor keeps a blinking caret, so pumpAndSettle never settles here.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    expect(find.text('corpo da nota'), findsWidgets);

    return (db: db, memo: memo);
  }

  testWidgets('archiving from the editor offers Undo on the list', (
    tester,
  ) async {
    final (:db, memo: _) = await openEditor(tester, archived: false);

    await tester.tap(find.byIcon(Icons.archive_outlined));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    // The editor closed and the note is archived.
    expect(find.text('lista de notas'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final stored = await db.select(db.memos).get();
      expect(stored.single.isArchived, isTrue);
    });

    // Undo puts the note back without leaving the list.
    await tester.tap(find.text('Undo'));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    await tester.runAsync(() async {
      final stored = await db.select(db.memos).get();
      expect(stored.single.isArchived, isFalse);
    });
  });

  testWidgets('an archived note unarchives from the same slot, with Undo', (
    tester,
  ) async {
    final (:db, memo: _) = await openEditor(tester, archived: true);

    // The slot shows the opposite action, not the one that was already taken.
    expect(find.byIcon(Icons.archive_outlined), findsNothing);
    await tester.tap(find.byIcon(Icons.unarchive));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('lista de notas'), findsOneWidget);
    expect(find.text('Note removed from archive'), findsOneWidget);
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final stored = await db.select(db.memos).get();
      expect(stored.single.isArchived, isFalse);
    });

    // Undo archives it again.
    await tester.tap(find.text('Undo'));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    await tester.runAsync(() async {
      final stored = await db.select(db.memos).get();
      expect(stored.single.isArchived, isTrue);
    });
  });

  testWidgets('a bar left on the list does not follow into the note', (
    tester,
  ) async {
    await openEditor(tester, archived: false, barBefore: 'Barra da lista');

    // The note is open and the bar that belonged to the list is gone.
    expect(find.text('corpo da nota'), findsWidgets);
    expect(find.text('Barra da lista'), findsNothing);
  });

  testWidgets('the bar from the editor closes on its own', (tester) async {
    await openEditor(tester, archived: false);

    await tester.tap(find.byIcon(Icons.archive_outlined));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Undo'), findsOneWidget);
    // The bar lives for eight seconds, like the one the list shows after a
    // swipe; then it closes by itself.
    await tester.pump(const Duration(seconds: 9));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Undo'), findsNothing);
  });
}
