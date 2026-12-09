// test/tag_filter_test.dart

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  /// Lets the Drift stream and the tag cache settle after a write.
  Future<void> settle() async {
    await Future<void>.delayed(const Duration(milliseconds: 40));
  }

  test('the filter narrows the home but leaves the full list alone', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final provider = MemoProvider(db);
    await settle();

    final work = await provider.createTag('Work', color: 1);
    final home = await provider.createTag('Home', color: 2);
    final first = await provider.createNewMemo();
    final second = await provider.createNewMemo();
    await provider.setMemoTags(first.uuid, [work.id, home.id]);
    await provider.setMemoTags(second.uuid, [work.id]);
    await settle();

    provider.setActiveTag(home);
    expect(provider.homeMemos.map((m) => m.uuid), [first.uuid]);
    // activeMemos is the full active library; the widget and other callers
    // must not see the filter.
    expect(provider.activeMemos, hasLength(2));

    provider.setActiveTag(null);
    expect(provider.homeMemos, hasLength(2));
  });

  test('the counts leave archived and trashed notes out', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final provider = MemoProvider(db);
    await settle();

    final work = await provider.createTag('Work', color: 1);
    final active = await provider.createNewMemo();
    final archived = await provider.createNewMemo();
    final trashed = await provider.createNewMemo();
    for (final memo in [active, archived, trashed]) {
      await provider.setMemoTags(memo.uuid, [work.id]);
    }
    await provider.archiveMemoStatus(archived.uuid, true);
    await provider.softDeleteMultiple([trashed.uuid]);
    await settle();

    expect(provider.tagNoteCounts[work.id], 1);
  });

  test('the search respects the active tag', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final provider = MemoProvider(db);
    await settle();

    final work = await provider.createTag('Work', color: 1);
    final home = await provider.createTag('Home', color: 2);
    final first = await provider.createNewMemo();
    final second = await provider.createNewMemo();
    await db.saveMemoRow(first.copyWith(title: 'Alpha'));
    await db.saveMemoRow(second.copyWith(title: 'Alpha'));
    await provider.setMemoTags(first.uuid, [work.id]);
    await provider.setMemoTags(second.uuid, [home.id]);
    await settle();

    final workResults = await provider.searchMemos('Alpha', tagId: work.id);
    expect(workResults.map((m) => m.uuid), [first.uuid]);
    final allResults = await provider.searchMemos('Alpha');
    expect(allResults, hasLength(2));
  });

  test(
    'renaming the active tag updates it and deleting it clears it',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final provider = MemoProvider(db);
      await settle();

      final tag = await provider.createTag('Work', color: 3);
      provider.setActiveTag(tag);
      await provider.updateTag(tag.id, name: 'Job', color: 4);
      expect(provider.activeTag?.name, 'Job');
      expect(provider.activeTag?.color, 4);

      await provider.deleteTag(tag.id);
      expect(provider.activeTag, isNull);
    },
  );
}
