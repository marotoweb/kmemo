// test/two_device_image_sync_test.dart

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
import 'package:kmemo/services/encryption_service.dart';
import 'package:kmemo/services/image_attachment_service.dart';
import 'package:kmemo/services/memo_serialization.dart';
import 'package:kmemo/services/storage_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _passphrase = 'frase secreta das imagens';

/// A shared remote folder: one note per uuid and one file per attachment.
class _Server extends StorageRepository {
  final Map<String, List<int>> notes = {};
  final Map<String, RemoteMemoInfo> infos = {};
  final Map<String, List<int>> attachments = {};
  int _clock = 0;
  bool encryption = false;

  void enableEncryption() => encryption = true;

  @override
  bool get isConfigured => true;

  @override
  String get backendId => kSyncBackendWebDav;

  @override
  String get storageName => 'WebDAV';

  @override
  bool get encryptionEnabled => encryption;

  @override
  Future<String?> getEncryptionPassphrase() async =>
      encryption ? _passphrase : null;

  @override
  Future<bool> adoptEncryption(String passphrase) async {
    encryption = true;
    EncryptionService.instance.enable(passphrase);
    return true;
  }

  @override
  Future<void> init() async {}

  @override
  Future<void> clearConfiguration() async {}

  String _path(String uuid) => 'kmemo/notes/$uuid.json';

  DateTime _nextRevision() =>
      DateTime.utc(2026, 1, 1).add(Duration(seconds: ++_clock));

  void write(Memo memo, List<Block> blocks) {
    notes[memo.uuid] = encodeRemoteMemo(
      memo,
      blocks,
      encryptionRequired: encryption,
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
    write(memo, blocks);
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
    attachments[attachmentId] = bytes;
    return 'kmemo/notes/attachments/${attachmentRemoteName(attachmentId)}';
  }

  @override
  Future<List<int>> downloadAttachment(String attachmentId) async {
    final bytes = attachments[attachmentId];
    if (bytes == null) throw RemoteHttpException(404, 'not found');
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
    final id = attachmentIdFromRemoteName(remoteFileId.split('/').last);
    if (id != null) attachments.remove(id);
  }
}

/// One device: its own database, its own support folder and the shared server.
class _Device {
  _Device({
    required this.name,
    required this.dir,
    required this.db,
    required this.provider,
    required this.service,
  });

  final String name;
  final Directory dir;
  final AppDatabase db;
  final MemoProvider provider;
  final ImageAttachmentService service;
}

Memo _memo(String uuid, {String title = 'nota', String images = '[]'}) => Memo(
  uuid: uuid,
  title: title,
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

Block _text(String memoUuid, String text) => Block(
  id: 0,
  uuid: '$memoUuid-text-$text',
  memoUuid: memoUuid,
  type: BlockType.text,
  content: {'text': text},
  sortOrder: 0,
  isDeleted: false,
);

Uint8List _jpeg({int width = 640, int height = 480, int red = 180}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(red, 90, 40));
  return Uint8List.fromList(img.encodeJpg(image, quality: 85));
}

typedef _Harness = ({_Server server, _Device a, _Device b, Directory root});

Future<_Harness> _start(WidgetTester tester) async {
  late _Server server;
  late _Device a;
  late _Device b;
  late Directory root;

  await tester.runAsync(() async {
    SharedPreferences.setMockInitialValues({});
    EncryptionService.instance.disable();
    root = await Directory.systemTemp.createTemp('kmemo_two_devices');
    final dirA = Directory('${root.path}/a')..createSync(recursive: true);
    final dirB = Directory('${root.path}/b')..createSync(recursive: true);

    server = _Server();
    final dbA = AppDatabase.forTesting(NativeDatabase.memory());
    final dbB = AppDatabase.forTesting(NativeDatabase.memory());
    a = _Device(
      name: 'A',
      dir: dirA,
      db: dbA,
      provider: MemoProvider(
        dbA,
        storage: server,
        attachmentServiceFactory: () =>
            ImageAttachmentService(baseDir: dirA.path),
      ),
      service: ImageAttachmentService(baseDir: dirA.path),
    );
    b = _Device(
      name: 'B',
      dir: dirB,
      db: dbB,
      provider: MemoProvider(
        dbB,
        storage: server,
        attachmentServiceFactory: () =>
            ImageAttachmentService(baseDir: dirB.path),
      ),
      service: ImageAttachmentService(baseDir: dirB.path),
    );
  });
  addTearDown(() async {
    a.provider.dispose();
    b.provider.dispose();
    await a.db.close();
    await b.db.close();
    await root.delete(recursive: true);
  });
  return (server: server, a: a, b: b, root: root);
}

/// Imports an image the way the editor does: through the sanitising pipeline.
///
/// `resize` false keeps the source dimensions, true reduces the long side to
/// [maxSide], so both paths of the feature are covered.
Future<String> _import(
  WidgetTester tester,
  _Device device, {
  required String memoUuid,
  required int sourceWidth,
  required int sourceHeight,
  bool resize = false,
  int maxSide = 480,
  int red = 180,
}) async {
  late String stored;
  await tester.runAsync(() async {
    final source = File('${device.dir.path}/source-$red.jpg');
    await source.writeAsBytes(
      _jpeg(width: sourceWidth, height: sourceHeight, red: red),
    );
    final imported = await device.service.import(
      sourcePath: source.path,
      memoUuid: memoUuid,
      maxSide: maxSide,
      resize: resize,
    );
    stored = imported.relativePath;
  });
  return stored;
}

Future<List<String>> _paths(
  WidgetTester tester,
  _Device device,
  String uuid,
) async {
  final paths = await tester.runAsync(() async {
    final memo = await (device.db.select(
      device.db.memos,
    )..where((t) => t.uuid.equals(uuid))).getSingleOrNull();
    if (memo == null) return <String>[];
    return attachmentPathsFromJson(memo.imageAttachments);
  });
  return paths ?? const [];
}

Future<void> _tick(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 1100)),
  );
}

Future<void> _sync(WidgetTester tester, _Device device) async {
  await tester.runAsync(() async {
    await device.provider.performSync(force: true);
  });
}

Future<void> _saveNote(
  WidgetTester tester,
  _Device device,
  Memo memo,
  List<Block> blocks,
) async {
  await tester.runAsync(() async {
    await device.provider.saveMemo(memo, blocks);
  });
}

Future<Memo?> _stored(WidgetTester tester, _Device device, String uuid) async {
  return tester.runAsync<Memo?>(
    () => (device.db.select(
      device.db.memos,
    )..where((t) => t.uuid.equals(uuid))).getSingleOrNull(),
  );
}

Future<List<Block>> _blocks(
  WidgetTester tester,
  _Device device,
  String uuid,
) async {
  final blocks = await tester.runAsync<List<Block>>(
    () => device.provider.loadBlocks(uuid),
  );
  return blocks ?? const [];
}

Future<bool> _fileExists(
  WidgetTester tester,
  _Device device,
  String stored,
) async {
  final exists = await tester.runAsync(
    () async => File(device.service.resolve(stored)).existsSync(),
  );
  return exists ?? false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('A publishes a note with two images and B receives both', (
    tester,
  ) async {
    final h = await _start(tester);
    const uuid = 'note-shared';

    // A: one image kept at full size, one resized.
    final original = await _import(
      tester,
      h.a,
      memoUuid: uuid,
      sourceWidth: 1200,
      sourceHeight: 800,
      red: 10,
    );
    final resized = await _import(
      tester,
      h.a,
      memoUuid: uuid,
      sourceWidth: 1200,
      sourceHeight: 800,
      resize: true,
      maxSide: 480,
      red: 20,
    );
    await _saveNote(
      tester,
      h.a,
      _memo(uuid, images: jsonEncode([original, resized])),
      [_text(uuid, 'duas imagens')],
    );
    await _sync(tester, h.a);

    final ids = [original, resized].map(attachmentIdFromPath).toList();
    expect(h.server.attachments.keys, containsAll(ids));

    await _sync(tester, h.b);

    final onB = await _paths(tester, h.b, uuid);
    expect(onB, [original, resized]);
    expect(await _stored(tester, h.b, uuid), isNotNull);
    for (final path in onB) {
      expect(await _fileExists(tester, h.b, path), isTrue, reason: path);
    }
    // The resized copy kept its ratio and travelled as the small file.
    final decoded = await tester.runAsync(() async {
      final bytes = await File('${h.b.dir.path}/$resized').readAsBytes();
      return img.decodeImage(bytes);
    });
    expect(
      decoded!.width < 600,
      isTrue,
      reason: 'the resized image is smaller than the source',
    );
  });

  testWidgets('both devices add an image to the same note', (tester) async {
    final h = await _start(tester);
    const uuid = 'note-both';

    final first = await _import(
      tester,
      h.a,
      memoUuid: uuid,
      sourceWidth: 800,
      sourceHeight: 600,
      red: 30,
    );
    await _saveNote(tester, h.a, _memo(uuid, images: jsonEncode([first])), [
      _text(uuid, 'inicio'),
    ]);
    await _sync(tester, h.a);
    await _sync(tester, h.b);
    expect(await _paths(tester, h.b, uuid), [first]);
    await _tick(tester);

    // B adds its own image to the note it just received.
    final second = await _import(
      tester,
      h.b,
      memoUuid: uuid,
      sourceWidth: 800,
      sourceHeight: 600,
      red: 60,
    );
    final onB = await _stored(tester, h.b, uuid);
    final blocksB = await _blocks(tester, h.b, uuid);
    await _saveNote(
      tester,
      h.b,
      onB!.copyWith(imageAttachments: jsonEncode([first, second])),
      blocksB,
    );
    await _sync(tester, h.b);

    await _sync(tester, h.a);
    expect(await _paths(tester, h.a, uuid), [first, second]);
    expect(
      h.server.attachments.keys,
      containsAll([attachmentIdFromPath(first), attachmentIdFromPath(second)]),
    );
  });

  testWidgets('an image removed on A leaves B after the delay', (tester) async {
    final h = await _start(tester);
    const uuid = 'note-remove';
    final keep = await _import(
      tester,
      h.a,
      memoUuid: uuid,
      sourceWidth: 600,
      sourceHeight: 400,
      red: 40,
    );
    final drop = await _import(
      tester,
      h.a,
      memoUuid: uuid,
      sourceWidth: 600,
      sourceHeight: 400,
      red: 50,
    );
    await _saveNote(
      tester,
      h.a,
      _memo(uuid, images: jsonEncode([keep, drop])),
      [_text(uuid, 'duas')],
    );
    await _sync(tester, h.a);
    await _sync(tester, h.b);
    expect(await _paths(tester, h.b, uuid), [keep, drop]);
    await _tick(tester);

    // A removes the second image and publishes the shorter note.
    final onA = await _stored(tester, h.a, uuid);
    final blocksA = await _blocks(tester, h.a, uuid);
    await _saveNote(
      tester,
      h.a,
      onA!.copyWith(imageAttachments: jsonEncode([keep])),
      blocksA,
    );
    await _sync(tester, h.a);

    // The file must stay until the delay passes.
    expect(
      h.server.attachments.containsKey(attachmentIdFromPath(drop)),
      isTrue,
    );

    // B pulls the new note and loses the reference.
    await _sync(tester, h.b);
    expect(await _paths(tester, h.b, uuid), [keep]);
    expect(
      await _fileExists(tester, h.b, drop),
      isTrue,
      reason: 'still in the delay',
    );

    // Pretend the delay passed on B.
    await tester.runAsync(() async {
      await (h.b.db.update(
        h.b.db.attachmentSync,
      )..where((t) => t.attachmentId.equals(attachmentIdFromPath(drop)))).write(
        AttachmentSyncCompanion(
          firstUnreferencedAt: Value(
            DateTime.now().toUtc().subtract(const Duration(days: 2)),
          ),
        ),
      );
    });
    await _sync(tester, h.b);

    expect(
      h.server.attachments.containsKey(attachmentIdFromPath(drop)),
      isFalse,
    );
    expect(await _fileExists(tester, h.b, drop), isFalse);

    // A still has its own file: its sweep deletes it after its own delay.
    expect(await _fileExists(tester, h.a, drop), isTrue);
  });

  testWidgets('an image A deleted is restored when B kept it offline', (
    tester,
  ) async {
    final h = await _start(tester);
    const uuid = 'note-repair';
    final kept = await _import(
      tester,
      h.a,
      memoUuid: uuid,
      sourceWidth: 600,
      sourceHeight: 400,
      red: 70,
    );
    final deleted = await _import(
      tester,
      h.a,
      memoUuid: uuid,
      sourceWidth: 600,
      sourceHeight: 400,
      red: 80,
    );
    await _saveNote(
      tester,
      h.a,
      _memo(uuid, images: jsonEncode([kept, deleted])),
      [_text(uuid, 'as duas')],
    );
    await _sync(tester, h.a);
    await _sync(tester, h.b);
    await _tick(tester);

    // A removes the image and deletes the file at once.
    final onA = await _stored(tester, h.a, uuid);
    final blocksA = await _blocks(tester, h.a, uuid);
    await _saveNote(
      tester,
      h.a,
      onA!.copyWith(imageAttachments: jsonEncode([kept])),
      blocksA,
    );
    await _sync(tester, h.a);
    final manual = await tester.runAsync(
      () => h.a.provider.deleteUnusedAttachmentsNow(),
    );
    expect(manual, 1);
    expect(
      h.server.attachments.containsKey(attachmentIdFromPath(deleted)),
      isFalse,
    );
    await _tick(tester);

    // B, offline until now, edits its copy without touching the image.
    final onB = await _stored(tester, h.b, uuid);
    final blocksB = await _blocks(tester, h.b, uuid);
    await _saveNote(
      tester,
      h.b,
      onB!.copyWith(title: 'editada offline'),
      blocksB,
    );
    await _sync(tester, h.b);

    // B's version is canonical and its image is back on the server.
    expect(
      h.server.attachments.containsKey(attachmentIdFromPath(deleted)),
      isTrue,
      reason: 'the returning device restores the file',
    );
    final onServer = decodeRemoteMemo(h.server.notes[uuid]!)!;
    expect(onServer.memo.title, 'editada offline');

    // A pulls B's version and the image comes back to it too.
    await _sync(tester, h.a);
    expect(await _paths(tester, h.a, uuid), contains(deleted));
    expect(await _fileExists(tester, h.a, deleted), isTrue);
  });

  testWidgets('concurrent removals keep the images each copy still uses', (
    tester,
  ) async {
    final h = await _start(tester);
    const uuid = 'note-conflict';
    final one = await _import(
      tester,
      h.a,
      memoUuid: uuid,
      sourceWidth: 600,
      sourceHeight: 400,
      red: 90,
    );
    final two = await _import(
      tester,
      h.a,
      memoUuid: uuid,
      sourceWidth: 600,
      sourceHeight: 400,
      red: 100,
    );
    await _saveNote(tester, h.a, _memo(uuid, images: jsonEncode([one, two])), [
      _text(uuid, 'duas'),
    ]);
    await _sync(tester, h.a);
    await _sync(tester, h.b);
    await _tick(tester);

    // A removes the first image, B removes the second, both while the other
    // is offline. Each version is a conflict for the other one.
    final onA = await _stored(tester, h.a, uuid);
    await _saveNote(
      tester,
      h.a,
      onA!.copyWith(imageAttachments: jsonEncode([two])),
      await _blocks(tester, h.a, uuid),
    );
    // Distinct seconds, or each device would record the other's upload as the
    // one it already knows (payload timestamps are compared by second).
    await _tick(tester);
    final onB = await _stored(tester, h.b, uuid);
    await _saveNote(
      tester,
      h.b,
      onB!.copyWith(imageAttachments: jsonEncode([one])),
      await _blocks(tester, h.b, uuid),
    );

    await _sync(tester, h.a);
    await _sync(tester, h.b);
    await _sync(tester, h.a);

    // A's copy of the conflict references one image, B's the other; neither
    // file may be deleted.
    expect(h.server.attachments.containsKey(attachmentIdFromPath(one)), isTrue);
    expect(h.server.attachments.containsKey(attachmentIdFromPath(two)), isTrue);

    final notesOnA = await tester.runAsync(
      () => h.a.db.select(h.a.db.memos).get(),
    );
    final referencedA = notesOnA!
        .expand((m) => attachmentPathsFromJson(m.imageAttachments))
        .map(attachmentIdFromPath)
        .toSet();
    expect(
      referencedA,
      containsAll([attachmentIdFromPath(one), attachmentIdFromPath(two)]),
    );
  });

  testWidgets('an encrypted folder carries the image to the other device', (
    tester,
  ) async {
    final h = await _start(tester);
    h.server.enableEncryption();
    EncryptionService.instance.enable(_passphrase);
    const uuid = 'note-crypto';

    final stored = await _import(
      tester,
      h.a,
      memoUuid: uuid,
      sourceWidth: 700,
      sourceHeight: 500,
      red: 110,
    );
    await _saveNote(tester, h.a, _memo(uuid, images: jsonEncode([stored])), [
      _text(uuid, 'encriptada'),
    ]);
    await _sync(tester, h.a);

    final id = attachmentIdFromPath(stored);
    final remote = h.server.attachments[id]!;
    expect(EncryptionService.looksEncryptedBytes(remote), isTrue);
    expect(decodeAttachment(remote), isNotNull);

    // The other device has the same passphrase and reads it.
    EncryptionService.instance.enable(_passphrase);
    await _sync(tester, h.b);
    expect(await _paths(tester, h.b, uuid), [stored]);
    expect(await _fileExists(tester, h.b, stored), isTrue);
    final decoded = await tester.runAsync(() async {
      final bytes = await File('${h.b.dir.path}/$stored').readAsBytes();
      return img.decodeImage(bytes);
    });
    expect(decoded, isNotNull);
  });
}
