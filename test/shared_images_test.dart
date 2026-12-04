// test/shared_images_test.dart

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kmemo/database/database.dart';
import 'package:kmemo/models/attachment_paths.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/services/image_attachment_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Directory> _tempDir() async {
  final dir = await Directory.systemTemp.createTemp('kmemo_shared_images');
  addTearDown(() => dir.delete(recursive: true));
  return dir;
}

Future<String> _writeJpeg(Directory dir, String name) async {
  final image = img.Image(width: 40, height: 30);
  img.fill(image, color: img.ColorRgb8(30, 120, 60));
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(img.encodeJpg(image, quality: 90));
  return file.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the caption and the shared images become one note', () async {
    final support = await _tempDir();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final provider = MemoProvider(
      db,
      attachmentServiceFactory: () =>
          ImageAttachmentService(baseDir: support.path),
    );
    addTearDown(() async {
      provider.dispose();
      await db.close();
    });

    final first = await _writeJpeg(support, 'a.jpg');
    final second = await _writeJpeg(support, 'b.jpg');
    final note = await provider.createNoteFromSharedImages(
      sourcePaths: [first, second],
      maxSide: 40,
      resize: false,
      caption: 'legenda partilhada',
    );

    expect(note, isNotNull);
    final created = note!;
    final stored = await (db.select(
      db.memos,
    )..where((t) => t.uuid.equals(created.uuid))).getSingle();
    expect(attachmentPathsFromJson(stored.imageAttachments), hasLength(2));
    final blocks = await db.getBlocksForMemo(created.uuid);
    expect(blocks.single.content['text'], 'legenda partilhada');
  });

  test('a shared file that is not an image is skipped', () async {
    final support = await _tempDir();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final provider = MemoProvider(
      db,
      attachmentServiceFactory: () =>
          ImageAttachmentService(baseDir: support.path),
    );
    addTearDown(() async {
      provider.dispose();
      await db.close();
    });

    final good = await _writeJpeg(support, 'good.jpg');
    final bad = File('${support.path}/bad.jpg');
    await bad.writeAsString('not an image');

    final note = await provider.createNoteFromSharedImages(
      sourcePaths: [bad.path, good],
      maxSide: 40,
      resize: false,
    );

    expect(note, isNotNull);
    final created = note!;
    final stored = await (db.select(
      db.memos,
    )..where((t) => t.uuid.equals(created.uuid))).getSingle();
    expect(attachmentPathsFromJson(stored.imageAttachments), hasLength(1));
  });

  test('nothing importable and no caption creates no note', () async {
    final support = await _tempDir();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final provider = MemoProvider(
      db,
      attachmentServiceFactory: () =>
          ImageAttachmentService(baseDir: support.path),
    );
    addTearDown(() async {
      provider.dispose();
      await db.close();
    });

    final bad = File('${support.path}/bad.jpg');
    await bad.writeAsString('not an image');

    final note = await provider.createNoteFromSharedImages(
      sourcePaths: [bad.path],
      maxSide: 40,
      resize: false,
    );

    expect(note, isNull);
    expect(await db.select(db.memos).get(), isEmpty);
  });
}
