// test/attachment_sync_test.dart

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kmemo/database/database.dart';
import 'package:kmemo/models/attachment_paths.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/providers/theme_provider.dart';
import 'package:kmemo/services/encryption_service.dart';
import 'package:kmemo/services/image_attachment_service.dart';
import 'package:kmemo/services/memo_serialization.dart';
import 'package:kmemo/services/storage_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remote folder of notes and attachments, with the same layout the real
/// backends use: `<uuid>.json` and `attachments/<id>.kmi`.
class _FakeRemote extends StorageRepository {
  final Map<String, List<int>> notes = {};
  final Map<String, RemoteMemoInfo> infos = {};
  final Map<String, List<int>> attachments = {};
  int attachmentUploads = 0;
  int attachmentDownloads = 0;
  List<String> deletedAttachments = [];

  bool _encryptionEnabled = false;
  void enableEncryption() => _encryptionEnabled = true;

  @override
  bool get isConfigured => true;

  @override
  String get backendId => kSyncBackendWebDav;

  @override
  String get storageName => 'WebDAV';

  @override
  bool get encryptionEnabled => _encryptionEnabled;

  @override
  Future<void> init() async {}

  @override
  Future<void> clearConfiguration() async {}

  String _path(String uuid) => 'kmemo/notes/$uuid.json';

  DateTime _nextRevision() => DateTime.utc(
    2026,
    1,
    1,
  ).add(Duration(seconds: infos.length + notes.length + 1));

  void writeNote(Memo memo, List<Block> blocks) {
    notes[memo.uuid] = encodeRemoteMemo(
      memo,
      blocks,
      encryptionRequired: _encryptionEnabled,
    );
    infos[memo.uuid] = RemoteMemoInfo(
      remoteFileId: _path(memo.uuid),
      name: '${memo.uuid}.json',
      updatedAt: _nextRevision(),
    );
  }

  @override
  Future<String?> uploadMemo(
    Memo memo,
    List<Block> blocks, {
    List<String> tags = const [],
  }) async {
    writeNote(memo, blocks);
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
    notes.remove(uuid);
    infos.remove(uuid);
  }

  @override
  Future<List<RemoteMemoInfo>> listRemoteMemos() async => infos.values.toList();

  @override
  Future<RemoteMemo?> downloadMemo(String remoteFileId) async {
    final uuid = remoteFileId.split('/').last.replaceAll('.json', '');
    final bytes = notes[uuid];
    return bytes == null ? null : decodeRemoteMemo(bytes);
  }

  @override
  Future<String?> uploadAttachment(String attachmentId, List<int> bytes) async {
    attachmentUploads++;
    attachments[attachmentId] = bytes;
    return 'kmemo/notes/attachments/${attachmentRemoteName(attachmentId)}';
  }

  @override
  Future<List<int>> downloadAttachment(String attachmentId) async {
    attachmentDownloads++;
    final bytes = attachments[attachmentId];
    if (bytes == null) {
      throw RemoteHttpException(404, 'not found');
    }
    return bytes;
  }

  @override
  Future<List<RemoteAttachmentInfo>> listRemoteAttachments() async => [
    for (final id in attachments.keys)
      RemoteAttachmentInfo(
        remoteFileId: 'kmemo/notes/attachments/${attachmentRemoteName(id)}',
        name: attachmentRemoteName(id),
      ),
  ];

  @override
  Future<void> deleteAttachment(String remoteFileId) async {
    deletedAttachments.add(remoteFileId);
    final name = remoteFileId.split('/').last;
    final id = attachmentIdFromRemoteName(name);
    if (id != null) attachments.remove(id);
  }
}

Memo _memo(String uuid, {String images = '[]'}) => Memo(
  uuid: uuid,
  title: 'note',
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
  isSynced: false,
  colorIndex: 0,
  bgImageIndex: -1,
  imageAttachments: images,
  audioAttachments: '[]',
  linkAttachments: '[]',
  isArchived: false,
  isDeleted: false,
  isPinned: false,
  sortIndex: 0,
);

List<Block> _blocks(String memoUuid) => [
  Block(
    id: 0,
    uuid: '$memoUuid-block',
    memoUuid: memoUuid,
    type: BlockType.text,
    content: const {'text': 'hello'},
    sortOrder: 0,
    isDeleted: false,
  ),
];

Uint8List _jpeg([int size = 8]) {
  final image = img.Image(width: size, height: size);
  img.fill(image, color: img.ColorRgb8(200, 120, 40));
  return Uint8List.fromList(img.encodeJpg(image, quality: 90));
}

typedef _Harness = ({
  AppDatabase db,
  _FakeRemote remote,
  MemoProvider provider,
  ImageAttachmentService service,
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
  final service = ImageAttachmentService();
  await service.ensureBaseDir();
  addTearDown(() async {
    provider.dispose();
    await db.close();
  });
  return (db: db, remote: remote, provider: provider, service: service);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory supportDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    EncryptionService.instance.disable();
    supportDir = await Directory.systemTemp.createTemp('kmemo_attachments');
    addTearDown(() => supportDir.delete(recursive: true));
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => supportDir.path);
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
  });

  tearDown(EncryptionService.instance.disable);

  testWidgets('a local photo is uploaded once and then left alone', (
    tester,
  ) async {
    final h = await _start(tester);
    late String stored;

    await tester.runAsync(() async {
      final memo = _memo('memo-a');
      await h.db.saveMemoWithBlocks(memo, _blocks(memo.uuid));
      stored = await h.service.storeDownloaded(
        relativePath: 'attachments/${memo.uuid}/photo-1.jpg',
        bytes: _jpeg(),
      );
      await (h.db.update(h.db.memos)..where((t) => t.uuid.equals(memo.uuid)))
          .write(MemosCompanion(imageAttachments: Value(jsonEncode([stored]))));
      await h.db.backfillAttachmentRows();
      await h.provider.performSync(force: true);
    });

    final id = attachmentIdFromPath(stored);
    expect(h.remote.attachments.containsKey(id), isTrue);
    // Plain backend: the bytes are the file itself, no header.
    expect(h.remote.attachments[id], isNotEmpty);
    expect(
      EncryptionService.looksEncryptedBytes(h.remote.attachments[id]!),
      isFalse,
    );

    final rows = await tester.runAsync(() => h.db.getAttachmentRows());
    expect(rows!.single.isUploaded, isTrue);
    expect(rows.single.isEncrypted, isFalse);

    // Nothing changed: the second cycle does not upload it again.
    await tester.runAsync(() => h.provider.performSync(force: true));
    expect(h.remote.attachmentUploads, 1);
  });

  testWidgets('a photo added after the first sync is uploaded by the next', (
    tester,
  ) async {
    final h = await _start(tester);

    await tester.runAsync(() async {
      // The first cycle runs the once-per-run backfill, so a photo added after
      // it has to be registered by the edit itself.
      await h.provider.performSync(force: true);

      final memo = await h.provider.createNewMemo();
      final stored = await h.service.storeDownloaded(
        relativePath: 'attachments/${memo.uuid}/photo-late.jpg',
        bytes: _jpeg(),
      );
      await h.provider.saveMemo(
        memo.copyWith(imageAttachments: jsonEncode([stored])),
        [
          Block(
            id: 0,
            uuid: 'late-block',
            memoUuid: memo.uuid,
            type: BlockType.text,
            content: const {'text': 'late photo'},
            sortOrder: 0,
            isDeleted: false,
          ),
        ],
      );

      final rows = await h.db.getAttachmentRows();
      expect(
        rows.map((row) => row.attachmentId),
        contains(attachmentIdFromPath(stored)),
        reason: 'the edit must register the photo for the sync',
      );

      await h.provider.performSync(force: true);
      expect(
        h.remote.attachments.containsKey(attachmentIdFromPath(stored)),
        isTrue,
        reason: 'the next cycle uploads it without a restart',
      );
    });
  });

  testWidgets('a photo deleted on the server comes back with its note', (
    tester,
  ) async {
    final h = await _start(tester);
    late String id;

    await tester.runAsync(() async {
      final stored = await h.service.storeDownloaded(
        relativePath: 'attachments/memo-repair/photo-repair.jpg',
        bytes: _jpeg(),
      );
      id = attachmentIdFromPath(stored);
      final memo = _memo('memo-repair', images: jsonEncode([stored]));
      await h.db.saveMemoWithBlocks(memo, _blocks(memo.uuid));
      // The edit registers the photo for the sync (the row used to be created
      // only by the startup backfill).
      await h.provider.saveMemo(memo, _blocks(memo.uuid));
      await h.provider.performSync(force: true);
      expect(h.remote.attachments.containsKey(id), isTrue);

      // Another device removed the photo from its note and the sweep deleted
      // the file while this one was offline.
      h.remote.attachments.remove(id);

      // This note keeps the photo and is published: the file must come back,
      // or the note would point at something only this device has.
      final storedMemo = await (h.db.select(
        h.db.memos,
      )..where((t) => t.uuid.equals(memo.uuid))).getSingle();
      final blocks = await h.provider.loadBlocks(memo.uuid);
      await h.provider.saveMemo(storedMemo.copyWith(title: 'editada'), blocks);
      await h.provider.performSync(force: true);
    });

    expect(h.remote.attachments.containsKey(id), isTrue);
    expect(h.remote.attachmentUploads, 2);
  });

  testWidgets('a note pulled from the server brings its photo', (tester) async {
    final h = await _start(tester);
    const memoUuid = 'memo-remote';
    const attachmentId = 'photo-remote';
    const storedPath = 'attachments/$memoUuid/$attachmentId.jpg';

    await tester.runAsync(() async {
      h.remote.writeNote(
        _memo(memoUuid, images: jsonEncode([storedPath])),
        _blocks(memoUuid),
      );
      h.remote.attachments[attachmentId] = _jpeg();
      await h.provider.performSync(force: true);

      expect(
        File(h.service.resolve(storedPath)).existsSync(),
        isTrue,
        reason: 'the photo must be written with the path the note carries',
      );
      expect(File(h.service.thumbnailPath(storedPath)).existsSync(), isTrue);
    });

    expect(h.remote.attachmentDownloads, 1);
    final rows = await tester.runAsync(() => h.db.getAttachmentRows());
    expect(rows!.single.attachmentId, attachmentId);
    expect(rows.single.isUploaded, isTrue);
  });

  testWidgets('an encrypted backend receives an encrypted photo', (
    tester,
  ) async {
    EncryptionService.instance.enable('a passphrase for the folder');
    final h = await _start(tester);
    h.remote.enableEncryption();
    late String stored;

    await tester.runAsync(() async {
      final memo = _memo('memo-enc');
      await h.db.saveMemoWithBlocks(memo, _blocks(memo.uuid));
      stored = await h.service.storeDownloaded(
        relativePath: 'attachments/${memo.uuid}/photo-enc.jpg',
        bytes: _jpeg(),
      );
      await (h.db.update(h.db.memos)..where((t) => t.uuid.equals(memo.uuid)))
          .write(MemosCompanion(imageAttachments: Value(jsonEncode([stored]))));
      await h.db.backfillAttachmentRows();
      await h.provider.performSync(force: true);
    });

    final id = attachmentIdFromPath(stored);
    final uploaded = h.remote.attachments[id];
    expect(uploaded, isNotNull);
    // The plain photo never reaches an encrypted folder.
    expect(EncryptionService.looksEncryptedBytes(uploaded!), isTrue);
    expect(decodeAttachment(uploaded), isNotNull);

    final row = (await tester.runAsync(() => h.db.getAttachmentRows()))!.single;
    expect(row.isUploaded, isTrue);
    expect(row.isEncrypted, isTrue);
  });

  testWidgets('a copy stores the photo where its own path points', (
    tester,
  ) async {
    final h = await _start(tester);
    // A duplicate or a conflict copy keeps the paths of the note the photo was
    // imported for, so the folder in the path is not the copy's uuid. Writing
    // the file under the note uuid would leave the reference pointing at
    // nothing and the download would repeat on every cycle.
    const noteUuid = 'conflict-copy';
    const attachmentId = 'photo-shared';
    const storedPath = 'attachments/original-note/$attachmentId.jpg';

    await tester.runAsync(() async {
      h.remote.writeNote(
        _memo(noteUuid, images: jsonEncode([storedPath])),
        _blocks(noteUuid),
      );
      h.remote.attachments[attachmentId] = _jpeg();
      await h.provider.performSync(force: true);

      expect(File(h.service.resolve(storedPath)).existsSync(), isTrue);
      expect(File(h.service.thumbnailPath(storedPath)).existsSync(), isTrue);

      // The file is where the note looks, so the next cycle is quiet.
      await h.provider.performSync(force: true);
    });

    expect(h.remote.attachmentDownloads, 1);
  });

  testWidgets('an unused photo waits for the retention before it is deleted', (
    tester,
  ) async {
    final h = await _start(tester);

    await tester.runAsync(() async {
      final memo = _memo('memo-b');
      await h.db.saveMemoWithBlocks(memo, _blocks(memo.uuid));
      final stored = await h.service.storeDownloaded(
        relativePath: 'attachments/${memo.uuid}/photo-2.jpg',
        bytes: _jpeg(),
      );
      h.remote.attachments['photo-2'] = _jpeg();
      await h.db.insertAttachmentRowIfMissing(
        attachmentId: 'photo-2',
        memoUuid: memo.uuid,
        relativePath: stored,
      );
      await h.db.markAttachmentUploaded('photo-2', encrypted: false);

      // First cycle with the photo unreferenced: it is only stamped, never
      // deleted, because the reference set of one cycle is not proof.
      await h.provider.performSync(force: true);
      expect(h.remote.deletedAttachments, isEmpty);
      expect(File(h.service.resolve(stored)).existsSync(), isTrue);
      expect(
        (await h.db.getAttachmentRows()).single.firstUnreferencedAt,
        isNotNull,
      );

      // Two days later the delay (24 hours by default) has passed.
      await (h.db.update(
        h.db.attachmentSync,
      )..where((t) => t.attachmentId.equals('photo-2'))).write(
        AttachmentSyncCompanion(
          firstUnreferencedAt: Value(
            DateTime.now().toUtc().subtract(const Duration(days: 2)),
          ),
        ),
      );
      await h.provider.performSync(force: true);

      expect(h.remote.deletedAttachments, isNotEmpty);
      expect(File(h.service.resolve(stored)).existsSync(), isFalse);
      expect(await h.db.getAttachmentRows(), isEmpty);
    });
  });

  testWidgets('the manual cleanup deletes without waiting for the delay', (
    tester,
  ) async {
    final h = await _start(tester);

    await tester.runAsync(() async {
      final memo = _memo('memo-d');
      await h.db.saveMemoWithBlocks(memo, _blocks(memo.uuid));
      final stored = await h.service.storeDownloaded(
        relativePath: 'attachments/${memo.uuid}/photo-4.jpg',
        bytes: _jpeg(),
      );
      h.remote.attachments['photo-4'] = _jpeg();
      await h.db.insertAttachmentRowIfMissing(
        attachmentId: 'photo-4',
        memoUuid: memo.uuid,
        relativePath: stored,
      );
      await h.db.markAttachmentUploaded('photo-4', encrypted: false);

      // Never stamped: the automatic sweep would only start the countdown now.
      final deleted = await h.provider.deleteUnusedAttachmentsNow();

      expect(deleted, 1);
      expect(h.remote.deletedAttachments, isNotEmpty);
      expect(File(h.service.resolve(stored)).existsSync(), isFalse);
      expect(await h.db.getAttachmentRows(), isEmpty);
    });
  });

  testWidgets('the manual cleanup refuses while a note cannot be read', (
    tester,
  ) async {
    final h = await _start(tester);
    // A payload that cannot be decoded: the reference set of this device is
    // incomplete, so deleting photos on it could destroy one the note uses.
    h.remote.notes['broken'] = [0x7b, 0x00, 0x01];
    h.remote.infos['broken'] = RemoteMemoInfo(
      remoteFileId: 'kmemo/notes/broken.json',
      name: 'broken.json',
      updatedAt: DateTime.utc(2026, 1, 2),
    );

    await tester.runAsync(() async {
      await h.provider.performSync(force: true);
      expect(h.provider.undecryptableNotes, greaterThan(0));
      expect(await h.provider.deleteUnusedAttachmentsNow(), -2);
    });
  });

  testWidgets('the manual cleanup needs a configured backend', (tester) async {
    late AppDatabase db;
    late MemoProvider provider;
    await tester.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      provider = MemoProvider(db);
    });
    addTearDown(() async {
      provider.dispose();
      await db.close();
    });

    final deleted = await tester.runAsync(
      () => provider.deleteUnusedAttachmentsNow(),
    );
    expect(deleted, -1);
  });

  testWidgets('the retention setting disables the sweep when it is never', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({kImageOrphanRetentionDaysKey: 0});
    final h = await _start(tester);

    await tester.runAsync(() async {
      final memo = _memo('memo-c');
      await h.db.saveMemoWithBlocks(memo, _blocks(memo.uuid));
      final stored = await h.service.storeDownloaded(
        relativePath: 'attachments/${memo.uuid}/photo-3.jpg',
        bytes: _jpeg(),
      );
      h.remote.attachments['photo-3'] = _jpeg();
      await h.db.insertAttachmentRowIfMissing(
        attachmentId: 'photo-3',
        memoUuid: memo.uuid,
        relativePath: stored,
      );
      await h.db.markAttachmentUploaded('photo-3', encrypted: false);
      await (h.db.update(
        h.db.attachmentSync,
      )..where((t) => t.attachmentId.equals('photo-3'))).write(
        AttachmentSyncCompanion(
          firstUnreferencedAt: Value(
            DateTime.now().toUtc().subtract(const Duration(days: 400)),
          ),
        ),
      );

      await h.provider.performSync(force: true);
      expect(h.remote.deletedAttachments, isEmpty);
      expect(File(h.service.resolve(stored)).existsSync(), isTrue);
    });
  });
}
