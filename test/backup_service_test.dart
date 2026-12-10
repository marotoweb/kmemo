// test/backup_service_test.dart

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/services/backup_service.dart';
import 'package:kmemo/services/encryption_service.dart';
import 'package:kmemo/services/image_attachment_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The 1x1 PNG used as an attachment: enough to run the store path, small
/// enough to keep the test fast.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8'
  'z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  late AppDatabase db;
  late MemoProvider provider;

  final now = DateTime.utc(2026, 12, 10, 12);

  Future<void> insertNote(
    AppDatabase database, {
    required String uuid,
    required String title,
    String body = 'body',
    bool isArchived = false,
    bool isDeleted = false,
    String tagId = '',
    String imagePaths = '[]',
  }) async {
    await database
        .into(database.memos)
        .insert(
          Memo(
            uuid: uuid,
            title: title,
            createdAt: now,
            updatedAt: now,
            isSynced: true,
            colorIndex: 0,
            bgImageIndex: -1,
            imageAttachments: imagePaths,
            audioAttachments: '[]',
            linkAttachments: '[]',
            isArchived: isArchived,
            isDeleted: isDeleted,
            isPinned: false,
            sortIndex: 0,
          ),
        );
    await database
        .into(database.blocks)
        .insert(
          BlocksCompanion.insert(
            uuid: '$uuid-body',
            memoUuid: uuid,
            type: BlockType.text,
            content: Value({'text': body}),
            sortOrder: const Value(0),
            isDeleted: const Value(false),
          ),
        );
    if (tagId.isNotEmpty) {
      await database.setMemoTags(uuid, [tagId]);
    }
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({'language_code': 'pt'});
    PackageInfo.setMockInitialValues(
      appName: 'kMemo',
      packageName: 'com.marotoweb.kmemo',
      version: '0.5.0',
      buildNumber: '29',
      buildSignature: '',
    );
    dir = await Directory.systemTemp.createTemp('kmemo-backup-test');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    provider = MemoProvider(
      db,
      attachmentServiceFactory: () => ImageAttachmentService(baseDir: dir.path),
    );
    await insertNote(db, uuid: 'memo-1', title: 'Nota ativa');
    await insertNote(
      db,
      uuid: 'memo-2',
      title: 'Nota no lixo',
      isDeleted: true,
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('a plain copy keeps notes, tags and images', () async {
    await db.insertTag(
      id: 'tag-1',
      name: 'Trabalho',
      key: 'trabalho',
      createdAt: now,
      changedAt: now,
      color: 1,
    );
    await db.setMemoTags('memo-1', ['tag-1']);
    await insertNote(
      db,
      uuid: 'memo-3',
      title: 'Com imagem',
      imagePaths: '["attachments/memo-3/img-1.png"]',
    );
    final service = ImageAttachmentService(baseDir: dir.path);
    await service.storeDownloaded(
      relativePath: 'attachments/memo-3/img-1.png',
      bytes: _png,
    );

    final bytes = await provider.buildBackupFile(includeImages: true);
    final data = BackupService.decode(bytes);

    expect(data.encrypted, isFalse);
    expect(data.noteCount, 3);
    expect(data.tags.single.name, 'Trabalho');
    expect(data.imageCount, 1);
    expect(data.images.keys.single, 'attachments/memo-3/img-1.png');

    // The trashed note travels with its flag.
    final trashed = data.notes.firstWhere((n) => n.memo.uuid == 'memo-2');
    expect(trashed.memo.isDeleted, isTrue);
  });

  test('an encrypted copy needs the passphrase', () async {
    final passphrase = 'uma frase bem comprida para o teste';
    final bytes = await provider.buildBackupFile(
      includeImages: false,
      passphrase: passphrase,
    );

    expect(EncryptionService.looksEncryptedBytes(bytes), isTrue);

    expect(
      () => BackupService.decode(bytes),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.passphraseRequired,
        ),
      ),
    );
    expect(
      () => BackupService.decode(bytes, passphrase: 'errada'),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.wrongPassphrase,
        ),
      ),
    );

    final data = BackupService.decode(bytes, passphrase: passphrase);
    expect(data.encrypted, isTrue);
    expect(data.noteCount, 2);
  });

  test('merging keeps a repeated note as a copy', () async {
    final bytes = await provider.buildBackupFile(includeImages: false);
    final data = BackupService.decode(bytes);

    final summary = await provider.importBackup(data, replace: false);

    expect(summary.notes, 2);
    expect(summary.copies, 2);
    final stored = await db.select(db.memos).get();
    expect(stored.length, 4);
    expect(stored.where((m) => m.title.endsWith('(Importada)')).length, 2);
  });

  test('replacing swaps the notes and keeps the tombstones', () async {
    final bytes = await provider.buildBackupFile(includeImages: false);
    final data = BackupService.decode(bytes);
    // A note created after the copy must disappear with the replacement.
    await insertNote(db, uuid: 'memo-local', title: 'Só deste telemóvel');

    final summary = await provider.importBackup(data, replace: true);

    expect(summary.notes, 2);
    expect(summary.copies, 0);
    final stored = await db.select(db.memos).get();
    expect(stored.length, 2);
    expect(stored.map((m) => m.uuid), containsAll(['memo-1', 'memo-2']));
    expect(stored.map((m) => m.uuid), isNot(contains('memo-local')));
  });

  test('images are written where the note expects them', () async {
    await insertNote(
      db,
      uuid: 'memo-3',
      title: 'Com imagem',
      imagePaths: '["attachments/memo-3/img-1.png"]',
    );
    final service = ImageAttachmentService(baseDir: dir.path);
    await service.storeDownloaded(
      relativePath: 'attachments/memo-3/img-1.png',
      bytes: _png,
    );
    final bytes = await provider.buildBackupFile(includeImages: true);
    final data = BackupService.decode(bytes);

    final otherDir = await Directory.systemTemp.createTemp('kmemo-backup-2');
    final otherDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(() async {
      await otherDb.close();
      await otherDir.delete(recursive: true);
    });
    final otherProvider = MemoProvider(
      otherDb,
      attachmentServiceFactory: () =>
          ImageAttachmentService(baseDir: otherDir.path),
    );

    final summary = await otherProvider.importBackup(data, replace: true);

    expect(summary.images, 1);
    final restored = File('${otherDir.path}/attachments/memo-3/img-1.png');
    expect(await restored.exists(), isTrue);
    final note = (await otherDb.select(otherDb.memos).get()).firstWhere(
      (m) => m.uuid == 'memo-3',
    );
    expect(note.imageAttachments, contains('attachments/memo-3/img-1.png'));
  });

  test('the suggested file name carries the date and the time', () {
    expect(
      BackupService.suggestedFileName(DateTime(2026, 12, 10, 9, 5)),
      'kmemo-backup-2026-12-10_0905.kmbak',
    );
  });

  test('a file from a newer kMemo is refused', () async {
    final bytes = _zip({
      'format': 'kmbak',
      'version': backupFormatVersion + 1,
      'notes': <dynamic>[],
      'tags': <dynamic>[],
      'images': <dynamic>[],
    });
    expect(
      () => BackupService.decode(bytes),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.newerVersion,
        ),
      ),
    );
  });

  test('an image path outside attachments is refused', () async {
    final bytes = _zip(
      {
        'format': 'kmbak',
        'version': 1,
        'notes': <dynamic>[],
        'tags': <dynamic>[],
        'images': <dynamic>['../evil.png'],
      },
      files: {
        'images/../evil.png': [1, 2, 3],
      },
    );
    expect(
      () => BackupService.decode(bytes),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.corrupt,
        ),
      ),
    );
  });

  test('random bytes are not a backup', () {
    expect(
      () => BackupService.decode(Uint8List.fromList([1, 2, 3, 4])),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.notABackup,
        ),
      ),
    );
  });
}

Uint8List _zip(
  Map<String, dynamic> manifest, {
  Map<String, List<int>> files = const {},
}) {
  final archive = Archive();
  final bytes = utf8.encode(jsonEncode(manifest));
  archive.addFile(ArchiveFile('manifest.json', bytes.length, bytes));
  files.forEach((name, data) {
    archive.addFile(ArchiveFile(name, data.length, data));
  });
  return Uint8List.fromList(ZipEncoder().encode(archive)!);
}
