// test/home_tag_filter_test.dart

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/main.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/services/kdrive_storage.dart';
import 'package:kmemo/ui/widgets/tag_count_badge.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  /// Seeds the tags and the notes before the provider exists, so no stream
  /// competes with the writes inside the test's real async zone.
  Future<void> seedData(WidgetTester tester, AppDatabase db) async {
    final now = DateTime.now().toUtc();
    await tester.runAsync(() async {
      for (final tag in [
        ('tag-work', 'Work', 'work', 1),
        ('tag-home', 'Home', 'home', 2),
        ('tag-empty', 'Empty', 'empty', null),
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
        ('memo-alpha', 'Alpha', 0),
        ('memo-beta', 'Beta', 1),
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
                isArchived: false,
                isDeleted: false,
                isPinned: false,
                sortIndex: memo.$3,
              ),
            );
      }
      await db.setMemoTags('memo-alpha', ['tag-work']);
      await db.setMemoTags('memo-beta', ['tag-home']);
    });
  }

  Widget buildApp(
    AppDatabase db,
    MemoProvider provider,
    KDriveStorage storage,
  ) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>.value(value: db),
        ChangeNotifierProvider<MemoProvider>.value(value: provider),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        Provider<KDriveStorage>.value(value: storage),
      ],
      child: const KMemoApp(),
    );
  }

  testWidgets('the drawer expands the tags and filters the home', (
    WidgetTester tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seedData(tester, db);
    final storage = KDriveStorage();
    final provider = MemoProvider(db, storage: storage);

    await tester.pumpWidget(buildApp(db, provider, storage));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);

    // Long-press opens the tag list without leaving the home.
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Tags'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const ValueKey('drawer_tag_tag-work')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer_tag_tag-home')), findsOneWidget);
    expect(find.byKey(const ValueKey('drawer_tag_tag-empty')), findsOneWidget);

    // The badge counts only the active notes with the tag, and zero is hidden.
    final workBadge = find.byKey(const ValueKey('drawer_tag_badge_tag-work'));
    expect(workBadge, findsOneWidget);
    expect(
      find.descendant(of: workBadge, matching: find.text('1')),
      findsOneWidget,
    );
    // The badge is a small circle, not a tall pill inside the ListTile.
    expect(tester.getSize(workBadge).height, 18);
    expect(tester.getSize(workBadge).width, lessThan(24));
    // The count follows the tag name instead of the far edge, so the row
    // does not look as wide as the drawer.
    final workName = find.descendant(
      of: find.byKey(const ValueKey('drawer_tag_tag-work')),
      matching: find.text('Work'),
    );
    expect(
      tester.getTopLeft(workBadge).dx - tester.getTopRight(workName).dx,
      lessThan(20),
    );
    expect(
      tester.getTopRight(workBadge).dx,
      lessThan(tester.getTopRight(find.byType(Drawer)).dx - 80),
    );
    // Only the tag icon carries the tag colour; the count stays neutral.
    expect(tester.widget<TagCountBadge>(workBadge).colorIndex, isNull);
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(const ValueKey('drawer_tag_tag-work')),
              matching: find.byIcon(Icons.sell),
            ),
          )
          .color,
      isNotNull,
    );
    expect(
      find.byKey(const ValueKey('drawer_tag_badge_tag-empty')),
      findsNothing,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('drawer_tag_tag-work')),
    );
    await tester.tap(find.byKey(const ValueKey('drawer_tag_tag-work')));
    await tester.pumpAndSettle();

    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('home-sort-filter-button')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    // The filter icon keeps the normal app bar colour whatever the tag.
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(const Key('home-sort-filter-button')),
              matching: find.byIcon(Icons.filter_list),
            ),
          )
          .color,
      isNull,
    );

    // One sheet holds the order and the filter; it stays open while the
    // user changes both.
    await tester.tap(find.byKey(const Key('home-sort-filter-button')));
    await tester.pumpAndSettle();
    expect(find.text('Sort and filter'), findsOneWidget);
    expect(find.text('Sort by'), findsOneWidget);
    expect(find.text('Filter by tag'), findsOneWidget);

    // The selected row has a check; the count must still line up with the
    // unselected rows.
    final selectedBadge = find.byKey(
      const ValueKey('filter_sheet_badge_tag-work'),
    );
    final unselectedBadge = find.byKey(
      const ValueKey('filter_sheet_badge_tag-home'),
    );
    expect(
      tester.getTopRight(selectedBadge).dx,
      tester.getTopRight(unselectedBadge).dx,
    );
    // The sheet keeps the counts neutral as well; the icon carries the colour.
    expect(tester.widget<TagCountBadge>(selectedBadge).colorIndex, isNull);
    expect(tester.widget<TagCountBadge>(unselectedBadge).colorIndex, isNull);
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(const ValueKey('filter_sheet_tag_tag-work')),
              matching: find.byIcon(Icons.sell),
            ),
          )
          .color,
      isNotNull,
    );

    await tester.tap(find.byKey(const Key('filter_sheet_all')));
    await tester.pumpAndSettle();
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);

    // The sheet is still open: choose the other tag without reopening it.
    await tester.tap(find.byKey(const ValueKey('filter_sheet_tag_tag-home')));
    await tester.pumpAndSettle();

    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
  });

  testWidgets('an empty tag explains why the home has no notes', (
    WidgetTester tester,
  ) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await seedData(tester, db);
    final storage = KDriveStorage();
    final provider = MemoProvider(db, storage: storage);

    await tester.pumpWidget(buildApp(db, provider, storage));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byKey(const Key('home-sort-filter-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('filter_sheet_tag_tag-empty')));
    await tester.pumpAndSettle();

    // The sheet stays open after the choice; dismiss it to see the home.
    await tester.tapAt(const Offset(400, 40));
    await tester.pumpAndSettle();

    expect(find.text('No notes with the tag Empty.'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'All notes'), findsOneWidget);
    // A tag without a colour leaves the icon in the normal app bar colour.
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(const Key('home-sort-filter-button')),
              matching: find.byIcon(Icons.filter_list),
            ),
          )
          .color,
      isNull,
    );

    await tester.tap(find.widgetWithText(TextButton, 'All notes'));
    await tester.pumpAndSettle();
    expect(find.text('Alpha'), findsOneWidget);
  });
}
