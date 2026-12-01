// test/trash_retention_test.dart

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late MemoProvider provider;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    provider = MemoProvider(db);
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
  });

  /// Creates a note already in the trash, with the moment it got there.
  Future<String> trashedNote(DateTime when, {String? remoteFileId}) async {
    final memo = await provider.createNewMemo();
    await (db.update(db.memos)..where((t) => t.uuid.equals(memo.uuid))).write(
      MemosCompanion(
        isDeleted: const Value(true),
        deletedAt: Value(when),
        remoteFileId: Value(remoteFileId),
        isSynced: const Value(true),
      ),
    );
    return memo.uuid;
  }

  Future<Memo?> stored(String uuid) {
    return (db.select(db.memos)..where((t) => t.uuid.equals(uuid)))
        .getSingleOrNull();
  }

  test('deleting a note stamps when it entered the trash', () async {
    final memo = await provider.createNewMemo();
    await provider.deleteMemo(memo.uuid);

    final row = (await stored(memo.uuid))!;
    expect(row.isDeleted, isTrue);
    expect(row.deletedAt, isNotNull);
    expect(
      DateTime.now().toUtc().difference(row.deletedAt!).inMinutes,
      lessThan(1),
    );
  });

  test('a note older than the retention is deleted for good', () async {
    SharedPreferences.setMockInitialValues({
      kTrashRetentionDaysKey: TrashRetention.month.days,
    });
    final old = DateTime.now().toUtc().subtract(const Duration(days: 31));
    final uuid = await trashedNote(old);

    expect(await provider.purgeExpiredTrash(), 1);
    expect(await stored(uuid), isNull);
  });

  test('a note inside the retention is kept', () async {
    SharedPreferences.setMockInitialValues({
      kTrashRetentionDaysKey: TrashRetention.month.days,
    });
    final recent = DateTime.now().toUtc().subtract(const Duration(days: 29));
    final uuid = await trashedNote(recent);

    expect(await provider.purgeExpiredTrash(), 0);
    expect(await stored(uuid), isNotNull);
  });

  test('"never" keeps every note in the trash', () async {
    SharedPreferences.setMockInitialValues({
      kTrashRetentionDaysKey: TrashRetention.never.days,
    });
    final ancient = DateTime.now().toUtc().subtract(const Duration(days: 400));
    final uuid = await trashedNote(ancient);

    expect(await provider.purgeExpiredTrash(), 0);
    expect(await stored(uuid), isNotNull);
  });

  test('restoring a note clears the countdown', () async {
    SharedPreferences.setMockInitialValues({
      kTrashRetentionDaysKey: TrashRetention.week.days,
    });
    final old = DateTime.now().toUtc().subtract(const Duration(days: 8));
    final uuid = await trashedNote(old);

    await provider.restoreMultiple([uuid]);
    final row = (await stored(uuid))!;
    expect(row.isDeleted, isFalse);
    expect(row.deletedAt, isNull);

    expect(await provider.purgeExpiredTrash(), 0);
    expect(await stored(uuid), isNotNull);
  });

  test('a trashed note without a date is never purged', () async {
    SharedPreferences.setMockInitialValues({
      kTrashRetentionDaysKey: TrashRetention.week.days,
    });
    final uuid = await trashedNote(DateTime.now().toUtc());
    await (db.update(db.memos)..where((t) => t.uuid.equals(uuid))).write(
      const MemosCompanion(deletedAt: Value(null)),
    );

    expect(await provider.purgeExpiredTrash(), 0);
    expect(await stored(uuid), isNotNull);
  });

  test('the cleanup publishes a tombstone for a synced note', () async {
    SharedPreferences.setMockInitialValues({
      kTrashRetentionDaysKey: TrashRetention.week.days,
    });
    final old = DateTime.now().toUtc().subtract(const Duration(days: 10));
    final uuid = await trashedNote(old);
    await (db.update(db.memos)..where((t) => t.uuid.equals(uuid))).write(
      MemosCompanion(remoteFileId: Value('kmemo/notes/$uuid.json')),
    );

    expect(await provider.purgeExpiredTrash(), 1);

    final tombstones = await db.select(db.syncTombstones).get();
    expect(tombstones.map((t) => t.uuid), contains(uuid));
  });
}
