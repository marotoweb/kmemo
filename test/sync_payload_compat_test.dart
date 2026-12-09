// test/sync_payload_compat_test.dart

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/services/encryption_service.dart';
import 'package:kmemo/services/memo_serialization.dart';
import 'package:kmemo/services/storage_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory remote folder that can hold payloads written by another version.
class _FakeRemote extends StorageRepository {
  final Map<String, List<int>> files = {};
  final Map<String, RemoteMemoInfo> infos = {};
  int _clock = 0;
  int uploads = 0;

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

  /// Writes a payload exactly as given, the way another version would.
  void writePayload(String uuid, Map<String, dynamic> payload) {
    files[uuid] = utf8.encode(jsonEncode(payload));
    infos[uuid] = RemoteMemoInfo(
      remoteFileId: 'kmemo/notes/$uuid.json',
      name: '$uuid.json',
      updatedAt: _nextRevision(),
    );
  }

  @override
  Future<String?> uploadMemo(
    Memo memo,
    List<Block> blocks, {
    List<String> tags = const [],
  }) async {
    uploads++;
    files[memo.uuid] = encodeRemoteMemo(
      memo,
      blocks,
      encryptionRequired: false,
    );
    infos[memo.uuid] = RemoteMemoInfo(
      remoteFileId: 'kmemo/notes/${memo.uuid}.json',
      name: '${memo.uuid}.json',
      updatedAt: _nextRevision(),
    );
    return 'kmemo/notes/${memo.uuid}.json';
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

  Map<String, dynamic> payloadOf(String uuid) =>
      jsonDecode(utf8.decode(files[uuid]!)) as Map<String, dynamic>;
}

const String _uuid = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

/// A note written by a newer kMemo: schema 2 and a field this build does not
/// know. [updatedAt] must move to make the remote copy look edited.
Map<String, dynamic> _newerPayload({
  required DateTime updatedAt,
  bool withReminder = true,
  int schema = 2,
}) => {
  'schema': schema,
  'memo': {
    'uuid': _uuid,
    'title': 'Nova',
    'createdAt': '2026-01-01T00:00:00.000Z',
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'colorIndex': 0,
    'bgImageIndex': -1,
    'imageAttachments': '[]',
    'audioAttachments': '[]',
    'linkAttachments': '[]',
    'isArchived': false,
    'isDeleted': false,
    'isPinned': false,
    if (withReminder) 'reminder': {'at': '2027-01-01T09:00:00.000Z'},
  },
  'blocks': [
    {
      'uuid': '$_uuid-block',
      'type': 'text',
      'content': {'text': 'corpo'},
      'sortOrder': 0,
      'isDeleted': false,
    },
  ],
  'syncedAt': '2026-01-01T00:00:00.000Z',
};

typedef _Harness = ({
  AppDatabase db,
  _FakeRemote remote,
  MemoProvider provider,
});

Future<_Harness> _start(WidgetTester tester) async {
  late AppDatabase db;
  late _FakeRemote remote;
  late MemoProvider provider;
  await tester.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    remote = _FakeRemote();
    provider = MemoProvider(db, storage: remote);
  });
  addTearDown(() async {
    provider.dispose();
    await db.close();
  });
  return (db: db, remote: remote, provider: provider);
}

Future<Memo> _stored(AppDatabase db, String uuid) =>
    (db.select(db.memos)..where((t) => t.uuid.equals(uuid))).getSingle();

Map<String, dynamic>? _memoExtras(Memo memo) {
  if (memo.remoteExtras == null) return null;
  return (decodePayloadExtras(memo.remoteExtras)['memo'] as Map?)
      ?.cast<String, dynamic>();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    EncryptionService.instance.disable();
  });
  tearDown(EncryptionService.instance.disable);

  testWidgets('a note from a newer kMemo is downloaded with its fields', (
    tester,
  ) async {
    final h = await _start(tester);
    h.remote.writePayload(
      _uuid,
      _newerPayload(updatedAt: DateTime.utc(2026, 2, 1)),
    );

    await tester.runAsync(() => h.provider.performSync(force: true));

    final stored = (await tester.runAsync(() => _stored(h.db, _uuid)))!;
    expect(stored.title, 'Nova');
    expect(stored.remoteSchema, 2);
    expect(_memoExtras(stored), {
      'reminder': {'at': '2027-01-01T09:00:00.000Z'},
    });
    // The home screen warns that the app is behind.
    await tester.pump();
    expect(h.provider.newerPayloadNotes, 1);
  });

  testWidgets('an edit here never publishes over a newer payload', (
    tester,
  ) async {
    final h = await _start(tester);
    final writtenAt = DateTime.utc(2026, 2, 1);
    h.remote.writePayload(_uuid, _newerPayload(updatedAt: writtenAt));
    await tester.runAsync(() => h.provider.performSync(force: true));

    await tester.runAsync(() async {
      final stored = await _stored(h.db, _uuid);
      final blocks = await h.db.getBlocksForMemo(_uuid);
      await h.provider.saveMemo(stored, blocks);
      await h.provider.performSync(force: true);
    });

    expect(h.remote.uploads, 0);
    final remote = h.remote.payloadOf(_uuid);
    expect(remote['schema'], 2);
    expect((remote['memo'] as Map)['reminder'], {
      'at': '2027-01-01T09:00:00.000Z',
    });
    final stored = (await tester.runAsync(() => _stored(h.db, _uuid)))!;
    // The edit stays local: the note is still waiting for the app update.
    expect(stored.isSynced, isFalse);
    await tester.pump();
    expect(h.provider.newerPayloadNotes, 1);
  });

  testWidgets('no conflict copy is saved from a newer payload', (tester) async {
    final h = await _start(tester);
    h.remote.writePayload(
      _uuid,
      _newerPayload(updatedAt: DateTime.utc(2026, 2, 1)),
    );
    await tester.runAsync(() => h.provider.performSync(force: true));

    // Both sides change: an edit here, another one on the newer device.
    await tester.runAsync(() async {
      final stored = await _stored(h.db, _uuid);
      final blocks = await h.db.getBlocksForMemo(_uuid);
      await h.provider.saveMemo(stored, blocks);
      h.remote.writePayload(
        _uuid,
        _newerPayload(updatedAt: DateTime.utc(2026, 2, 2)),
      );
      await h.provider.performSync(force: true);
    });

    final rows = (await tester.runAsync(() => h.db.select(h.db.memos).get()))!;
    expect(rows, hasLength(1));
    expect(rows.single.uuid, _uuid);
    expect(h.remote.uploads, 0);
    expect(h.remote.payloadOf(_uuid)['schema'], 2);
  });

  testWidgets('an older client cannot erase a newer field', (tester) async {
    final h = await _start(tester);
    h.remote.writePayload(
      _uuid,
      _newerPayload(updatedAt: DateTime.utc(2026, 2, 1)),
    );
    await tester.runAsync(() => h.provider.performSync(force: true));

    // 0.3.3 edits the note: it knows nothing about the field and writes a
    // payload without it and without the marker.
    h.remote.writePayload(
      _uuid,
      _newerPayload(
        updatedAt: DateTime.utc(2026, 2, 2),
        withReminder: false,
        schema: 0,
      )..remove('schema'),
    );
    await tester.runAsync(() => h.provider.performSync(force: true));

    final stored = (await tester.runAsync(() => _stored(h.db, _uuid)))!;
    expect(_memoExtras(stored), {
      'reminder': {'at': '2027-01-01T09:00:00.000Z'},
    });
    // The note still belongs to the newer version, so this one does not
    // publish it again.
    expect(stored.remoteSchema, 2);
    expect(h.remote.uploads, 0);
  });

  testWidgets('a note this build wrote is published with the marker', (
    tester,
  ) async {
    final h = await _start(tester);
    late String uuid;
    await tester.runAsync(() async {
      final memo = await h.provider.createNewMemo();
      uuid = memo.uuid;
      await h.provider.performSync(force: true);
    });

    final payload = h.remote.payloadOf(uuid);
    expect(payload['schema'], remotePayloadSchema);
    await tester.pump();
    expect(h.provider.newerPayloadNotes, 0);
  });
}
