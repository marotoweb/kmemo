// test/app_drawer_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/main.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/services/kdrive_storage.dart';
import 'package:kmemo/ui/screens/archive_screen.dart';
import 'package:kmemo/ui/screens/home_screen.dart';
import 'package:kmemo/ui/screens/trash_screen.dart';
import 'package:kmemo/ui/widgets/app_drawer.dart';
import 'package:kmemo/ui/widgets/memo_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<AppDatabase> seed(WidgetTester tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime.now().toUtc();
    await tester.runAsync(() async {
      for (final tag in [
        ('tag-work', 'Work', 'work', 1),
        ('tag-home', 'Home', 'home', 2),
      ]) {
        await db.insertTag(
          id: tag.$1,
          name: tag.$2,
          key: tag.$3,
          createdAt: now,
          changedAt: now,
          color: tag.$4,
        );
      }
      for (final memo in [
        ('memo-alpha', 'Alpha', false, false),
        ('memo-beta', 'Beta', false, false),
        ('memo-archived', 'Archived note', true, false),
        ('memo-trash', 'Trash note', false, true),
      ]) {
        await db
            .into(db.memos)
            .insert(
              Memo(
                uuid: memo.$1,
                title: memo.$2,
                createdAt: now,
                updatedAt: now,
                isSynced: false,
                colorIndex: 0,
                bgImageIndex: -1,
                imageAttachments: '[]',
                audioAttachments: '[]',
                linkAttachments: '[]',
                isArchived: memo.$3,
                isDeleted: memo.$4,
                isPinned: false,
                sortIndex: 0,
              ),
            );
      }
      await db.setMemoTags('memo-alpha', ['tag-work']);
      await db.setMemoTags('memo-beta', ['tag-home']);
      await db.setMemoTags('memo-archived', ['tag-work']);
    });
    return db;
  }

  Future<void> pumpApp(WidgetTester tester, AppDatabase db) async {
    final storage = KDriveStorage();
    final provider = MemoProvider(db, storage: storage);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<AppDatabase>.value(value: db),
          ChangeNotifierProvider<MemoProvider>.value(value: provider),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          Provider<KDriveStorage>.value(value: storage),
        ],
        child: const KMemoApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('the drawer navigates and highlights the current section', (
    WidgetTester tester,
  ) async {
    final db = await seed(tester);
    await pumpApp(tester, db);

    // Notes is selected on the home.
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, 'Notes')).selected,
      isTrue,
    );

    await tester.tap(find.widgetWithText(ListTile, 'Archive'));
    await tester.pumpAndSettle();
    expect(find.byType(ArchiveScreen), findsOneWidget);

    // Archive is selected, and the trash replaces it instead of stacking.
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Archive'))
          .selected,
      isTrue,
    );
    await tester.tap(find.widgetWithText(ListTile, 'Trash'));
    await tester.pumpAndSettle();
    expect(find.byType(TrashScreen), findsOneWidget);

    // The system back returns to the home, not to the archive.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('back closes the drawer instead of leaving the home', (
    WidgetTester tester,
  ) async {
    final db = await seed(tester);
    await pumpApp(tester, db);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Notes'), findsOneWidget);

    // At the root the drawer used to be skipped: the activity finished with
    // the menu still open.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ListTile, 'Notes'), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the tag list stays expanded after a restart', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({kTagsDrawerExpandedKey: true});
    final db = await seed(tester);
    await pumpApp(tester, db);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const ValueKey('drawer_tag_tag-work')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer_tag_tag-home')), findsOneWidget);
  });

  testWidgets('expanding and collapsing the tags is saved', (
    WidgetTester tester,
  ) async {
    final db = await seed(tester);
    await pumpApp(tester, db);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.longPress(find.widgetWithText(ListTile, 'Tags'));
    await tester.pumpAndSettle();
    expect(
      (await SharedPreferences.getInstance()).getBool(kTagsDrawerExpandedKey),
      isTrue,
    );

    await tester.longPress(find.widgetWithText(ListTile, 'Tags'));
    await tester.pumpAndSettle();
    expect(
      (await SharedPreferences.getInstance()).getBool(kTagsDrawerExpandedKey),
      isFalse,
    );
  });

  testWidgets('a tag in the archive drawer returns to the filtered home', (
    WidgetTester tester,
  ) async {
    final db = await seed(tester);
    await pumpApp(tester, db);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Archive'));
    await tester.pumpAndSettle();
    expect(find.byType(ArchiveScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.longPress(find.widgetWithText(ListTile, 'Tags'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final work = find.byKey(const ValueKey('drawer_tag_tag-work'));
    await tester.ensureVisible(work);
    await tester.tap(work);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsNothing);
    expect(find.text('Archived note'), findsNothing);
    expect(find.byType(MemoCard), findsOneWidget);
  });

  testWidgets('the expanded tag list scrolls in the drawer', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({kTagsDrawerExpandedKey: true});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final now = DateTime.now().toUtc();
    await tester.runAsync(() async {
      for (var i = 0; i < 24; i++) {
        await db.insertTag(
          id: 'tag-$i',
          name: 'Tag $i',
          key: 'tag-$i',
          createdAt: now,
          changedAt: now,
          color: null,
        );
      }
    });
    await pumpApp(tester, db);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final scrollbarFinder = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollbar),
    );
    // The hint appears when the drawer opens...
    expect(tester.widget<Scrollbar>(scrollbarFinder).thumbVisibility, isTrue);
    expect(tester.widget<Scrollbar>(scrollbarFinder).interactive, isTrue);

    // ...and fades away when the user does not scroll.
    await tester.pump(const Duration(milliseconds: 1600));
    expect(tester.widget<Scrollbar>(scrollbarFinder).thumbVisibility, isFalse);

    final drawerScrollable = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(drawerScrollable).position;
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.drag(drawerScrollable, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
  });

  testWidgets('the drawer does not flash a scrollbar when the list fits', (
    WidgetTester tester,
  ) async {
    final db = await seed(tester);
    await pumpApp(tester, db);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final scrollbar = tester.widget<Scrollbar>(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollbar),
      ),
    );
    expect(scrollbar.thumbVisibility, isFalse);
  });

  testWidgets('the drawer list leaves room for the navigation bar', (
    WidgetTester tester,
  ) async {
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    final db = await seed(tester);
    await pumpApp(tester, db);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final list = tester.widget<ListView>(
      find.descendant(of: find.byType(Drawer), matching: find.byType(ListView)),
    );
    expect(
      (list.padding as EdgeInsets).bottom,
      tester.view.viewPadding.bottom / tester.view.devicePixelRatio,
    );
  });

  testWidgets('a bar left on the list does not follow to another section', (
    WidgetTester tester,
  ) async {
    final db = await seed(tester);
    await pumpApp(tester, db);

    // A bar with Undo, as the list shows after an archive.
    ScaffoldMessenger.of(tester.element(find.text('Alpha'))).showSnackBar(
      const SnackBar(
        content: Text('Barra da lista'),
        duration: Duration(minutes: 5),
      ),
    );
    await tester.pump();
    expect(find.text('Barra da lista'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Archive'));
    await tester.pumpAndSettle();

    expect(find.byType(ArchiveScreen), findsOneWidget);
    expect(find.text('Barra da lista'), findsNothing);
  });
}
