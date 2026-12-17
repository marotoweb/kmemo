// test/memo_state_timestamp_test.dart

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Memo _memo(String uuid) {
  final now = DateTime.utc(2026, 1, 1);
  return Memo(
    uuid: uuid,
    title: 'Nota',
    createdAt: now,
    updatedAt: now,
    isSynced: true,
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
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a state change always moves the timestamp forward', (
    tester,
  ) async {
    late AppDatabase db;
    late MemoProvider provider;
    late String uuid;

    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      provider = MemoProvider(db);
      final memo = await provider.createNewMemo();
      uuid = memo.uuid;
    });
    addTearDown(() async {
      provider.dispose();
      await db.close();
    });

    // The stored timestamp is ahead of the clock, the case where a change
    // made now would otherwise look older than the last update.
    final future = DateTime.utc(2030, 1, 1);
    await tester.runAsync(() async {
      await (db.update(db.memos)..where((t) => t.uuid.equals(uuid))).write(
        MemosCompanion(updatedAt: Value(future), isSynced: const Value(true)),
      );
      await provider.archiveMultiple([uuid]);
    });

    final row = (await tester.runAsync(
      () =>
          (db.select(db.memos)..where((t) => t.uuid.equals(uuid))).getSingle(),
    ))!;
    expect(row.isArchived, isTrue);
    expect(row.isSynced, isFalse);
    // Strictly later, not equal: the other device compares seconds.
    expect(row.updatedAt.isAfter(future), isTrue);
  });

  testWidgets('a saved edit always moves the timestamp forward', (
    tester,
  ) async {
    late AppDatabase db;
    late MemoProvider provider;
    late String uuid;

    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      provider = MemoProvider(db);
      final memo = await provider.createNewMemo();
      uuid = memo.uuid;
      // The stored timestamp is ahead of the clock, the case where an edit
      // made now would otherwise look older than the last update.
      final future = DateTime.utc(2030, 1, 1);
      await (db.update(db.memos)..where((t) => t.uuid.equals(uuid))).write(
        MemosCompanion(updatedAt: Value(future), isSynced: const Value(true)),
      );
      final stored = (await (db.select(
        db.memos,
      )..where((t) => t.uuid.equals(uuid))).getSingle());
      await provider.saveMemo(stored.copyWith(title: 'Editada'), const []);
    });
    addTearDown(() async {
      provider.dispose();
      await db.close();
    });

    final row = (await tester.runAsync(
      () =>
          (db.select(db.memos)..where((t) => t.uuid.equals(uuid))).getSingle(),
    ))!;
    expect(row.title, 'Editada');
    expect(row.isSynced, isFalse);
    expect(
      row.updatedAt.isAfter(DateTime.utc(2030, 1, 1)),
      isTrue,
      reason: 'two edits in the same second must still look different',
    );
  });

  testWidgets('two changes in the same second still move the timestamp', (
    tester,
  ) async {
    late AppDatabase db;
    late MemoProvider provider;
    late String uuid;
    late DateTime firstStamp;
    late DateTime secondStamp;

    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      provider = MemoProvider(db);
      final memo = await provider.createNewMemo();
      uuid = memo.uuid;
      await provider.saveMemo(memo.copyWith(title: 'Primeira'), const []);
      firstStamp = (await (db.select(
        db.memos,
      )..where((t) => t.uuid.equals(uuid))).getSingle()).updatedAt;
      final first = await (db.select(
        db.memos,
      )..where((t) => t.uuid.equals(uuid))).getSingle();
      await provider.saveMemo(first.copyWith(title: 'Segunda'), const []);
      final second = await (db.select(
        db.memos,
      )..where((t) => t.uuid.equals(uuid))).getSingle();
      secondStamp = second.updatedAt;
      expect(second.title, 'Segunda');
    });
    addTearDown(() async {
      provider.dispose();
      await db.close();
    });

    expect(
      secondStamp.millisecondsSinceEpoch,
      greaterThan(firstStamp.millisecondsSinceEpoch),
      reason: 'two saves in the same second must still look different',
    );
  });

  testWidgets('a state change works before the note list has loaded', (
    tester,
  ) async {
    late AppDatabase db;
    late MemoProvider provider;
    const uuid = 'nota-ainda-nao-lida';

    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      // Written before the provider exists, so its in-memory list is empty.
      await db.saveMemoWithBlocks(_memo(uuid), const []);
      provider = MemoProvider(db);
      await provider.softDeleteMultiple([uuid]);
    });
    addTearDown(() async {
      provider.dispose();
      await db.close();
    });

    final row = (await tester.runAsync(
      () =>
          (db.select(db.memos)..where((t) => t.uuid.equals(uuid))).getSingle(),
    ))!;
    expect(row.isDeleted, isTrue);
    expect(row.isSynced, isFalse);
  });
}
