// test/tombstone_republish_test.dart

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/services/encryption_service.dart';
import 'package:kmemo/services/memo_serialization.dart';
import 'package:kmemo/services/storage_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory remote folder with the same revision behaviour as a real server.
class _Server extends StorageRepository {
  final Map<String, List<int>> files = {};
  final Map<String, RemoteMemoInfo> infos = {};
  int _clock = 0;
  int tombstoneUploads = 0;
  int noteUploads = 0;

  @override
  bool get isConfigured => true;

  @override
  String get backendId => kSyncBackendWebDav;

  @override
  String get storageName => 'WebDAV';

  @override
  bool get supportsAttachments => false;

  @override
  Future<void> init() async {}

  @override
  Future<void> clearConfiguration() async {}

  DateTime _nextRevision() =>
      DateTime.utc(2026, 1, 1).add(Duration(seconds: ++_clock));

  String _path(String uuid) => 'kmemo/notes/$uuid.json';

  void _store(String uuid, List<int> bytes) {
    files[uuid] = bytes;
    infos[uuid] = RemoteMemoInfo(
      remoteFileId: _path(uuid),
      name: '$uuid.json',
      updatedAt: _nextRevision(),
    );
  }

  void writeTombstone(String uuid, DateTime deletedAt) =>
      _store(uuid, encodeTombstone(uuid, deletedAt, encryptionRequired: false));

  void writeNote(String uuid, {String title = 'nota'}) {
    final updatedAt = DateTime.utc(2026, 2, 1);
    final memo = Memo(
      uuid: uuid,
      title: title,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: updatedAt,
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
    _store(uuid, encodeRemoteMemo(memo, const [], encryptionRequired: false));
  }

  @override
  Future<String?> uploadTombstone(
    String uuid,
    DateTime deletedAt, {
    String? remoteFileId,
  }) async {
    tombstoneUploads++;
    writeTombstone(uuid, deletedAt);
    return _path(uuid);
  }

  @override
  Future<String?> uploadMemo(
    Memo memo,
    List<Block> blocks, {
    List<String> tags = const [],
  }) async {
    noteUploads++;
    _store(
      memo.uuid,
      encodeRemoteMemo(memo, blocks, encryptionRequired: false),
    );
    return _path(memo.uuid);
  }

  @override
  Future<String?> uploadFile({
    required String fileName,
    required List<int> bytes,
  }) async => fileName;

  @override
  Future<void> deleteMemo(String remoteFileId) async {
    final uuid = remoteFileId.split('/').last.replaceAll('.json', '');
    files.remove(uuid);
    infos.remove(uuid);
  }

  @override
  Future<List<RemoteMemoInfo>> listRemoteMemos() async => infos.values.toList();

  @override
  Future<RemoteMemo?> downloadMemo(String remoteFileId) async {
    final uuid = remoteFileId.split('/').last.replaceAll('.json', '');
    final bytes = files[uuid];
    return bytes == null ? null : decodeRemoteMemo(bytes);
  }

  bool holdsTombstone(String uuid) {
    final bytes = files[uuid];
    if (bytes == null) return false;
    return decodeRemoteMemo(bytes)?.tombstone == true;
  }
}

const String _uuid = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
final DateTime _deletedAt = DateTime.utc(2026, 1, 5);

typedef _Device = ({AppDatabase db, _Server server, MemoProvider provider});

Future<_Device> _start(WidgetTester tester, _Server server) async {
  late AppDatabase db;
  late MemoProvider provider;
  // The database and its streams need the real event loop: created inside the
  // test's fake async zone they never complete.
  await tester.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    provider = MemoProvider(db, storage: server);
  });
  addTearDown(() async {
    provider.dispose();
    await db.close();
  });
  return (db: db, server: server, provider: provider);
}

Future<SyncTombstone> _storedTombstone(AppDatabase db) => (db.select(
  db.syncTombstones,
)..where((t) => t.uuid.equals(_uuid))).getSingle();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    EncryptionService.instance.disable();
  });
  tearDown(EncryptionService.instance.disable);

  testWidgets('a tombstone already on the server is not written again', (
    tester,
  ) async {
    final server = _Server()..writeTombstone(_uuid, _deletedAt);
    final device = await _start(tester, server);
    await tester.runAsync(() async {
      await device.db.recordTombstone(
        uuid: _uuid,
        deletedAt: _deletedAt,
        remoteFileId: server.infos[_uuid]!.remoteFileId,
        // Published, but the revision this device recorded is gone: the file
        // on the server has moved since.
        isUploaded: true,
      );
      await device.provider.performSync(force: true);
    });

    expect(server.tombstoneUploads, 0);
    final row = await tester.runAsync(() => _storedTombstone(device.db));
    expect(row!.isUploaded, isTrue);
    expect(
      row.remoteRevision!.isAtSameMomentAs(server.infos[_uuid]!.updatedAt),
      isTrue,
    );
  });

  testWidgets('a note that came back is overwritten by the tombstone', (
    tester,
  ) async {
    final server = _Server()..writeNote(_uuid);
    final device = await _start(tester, server);
    await tester.runAsync(() async {
      await device.db.recordTombstone(
        uuid: _uuid,
        deletedAt: _deletedAt,
        remoteFileId: server.infos[_uuid]!.remoteFileId,
      );
      await device.provider.performSync(force: true);
    });

    expect(server.tombstoneUploads, 1);
    expect(server.holdsTombstone(_uuid), isTrue);
  });

  testWidgets('two devices stop rewriting each other\'s tombstone', (
    tester,
  ) async {
    final server = _Server()..writeNote(_uuid);
    final first = await _start(tester, server);
    final second = await _start(tester, server);
    for (final device in [first, second]) {
      await tester.runAsync(() async {
        await device.db.recordTombstone(
          uuid: _uuid,
          deletedAt: _deletedAt,
          remoteFileId: server.infos[_uuid]!.remoteFileId,
          isUploaded: true,
        );
      });
    }

    // The first device publishes the deletion over the note that came back.
    await tester.runAsync(() => first.provider.performSync(force: true));
    expect(server.tombstoneUploads, 1);

    // The second one sees the new revision, reads the file and records it.
    await tester.runAsync(() => second.provider.performSync(force: true));
    expect(server.tombstoneUploads, 1);

    // Neither of them writes the tombstone again.
    await tester.runAsync(() => first.provider.performSync(force: true));
    await tester.runAsync(() => second.provider.performSync(force: true));
    expect(server.tombstoneUploads, 1);
    expect(server.holdsTombstone(_uuid), isTrue);
  });
}
