// test/widget_card_images_test.dart

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:kmemo/database/database.dart';
import 'package:kmemo/services/image_attachment_service.dart';
import 'package:kmemo/services/widget_service.dart';

Uint8List _jpeg({int red = 120}) {
  final image = img.Image(width: 300, height: 200);
  img.fill(image, color: img.ColorRgb8(red, 90, 60));
  return Uint8List.fromList(img.encodeJpg(image, quality: 85));
}

Memo _memo(String uuid, List<String> images) => Memo(
  uuid: uuid,
  title: 'nota',
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
  isSynced: true,
  colorIndex: 0,
  bgImageIndex: -1,
  imageAttachments: images.isEmpty
      ? '[]'
      : '[${images.map((p) => '"$p"').join(',')}]',
  audioAttachments: '[]',
  linkAttachments: '[]',
  isArchived: false,
  isDeleted: false,
  isPinned: false,
  sortIndex: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late ImageAttachmentService service;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kmemo_widget_strip');
    ImageAttachmentService.sharedBaseDir = dir.path;
    service = ImageAttachmentService(baseDir: dir.path);
  });

  tearDown(() async {
    ImageAttachmentService.sharedBaseDir = null;
    await dir.delete(recursive: true);
  });

  testWidgets('one image becomes a tall strip', (tester) async {
    await tester.runAsync(() async {
      final stored = 'attachments/m1/a.jpg';
      await service.storeDownloaded(relativePath: stored, bytes: _jpeg());

      final path = await WidgetService.buildCardImageStrip(
        _memo('m1', [stored]),
        dir.path,
      );
      expect(path, isNotNull);
      final file = File('${dir.path}/$path');
      expect(file.existsSync(), isTrue);

      final strip = img.decodeImage(file.readAsBytesSync())!;
      expect(strip.width, 640);
      expect(strip.height, 300);
    });
  });

  testWidgets('four images share a shorter strip', (tester) async {
    await tester.runAsync(() async {
      final paths = <String>[];
      for (var i = 0; i < 4; i++) {
        paths.add('attachments/m2/p$i.jpg');
        await service.storeDownloaded(
          relativePath: paths.last,
          bytes: _jpeg(red: 100 + i * 10),
        );
      }
      final stripPath = await WidgetService.buildCardImageStrip(
        _memo('m2', paths),
        dir.path,
      );
      final strip = img.decodeImage(
        File('${dir.path}/$stripPath').readAsBytesSync(),
      )!;
      expect(strip.width, 640);
      expect(strip.height, 200);
    });
  });

  testWidgets('more than four images darken the last tile', (tester) async {
    await tester.runAsync(() async {
      final paths = <String>[];
      for (var i = 0; i < 6; i++) {
        paths.add('attachments/m3/p$i.jpg');
        await service.storeDownloaded(
          relativePath: paths.last,
          bytes: _jpeg(red: 200),
        );
      }
      final stripPath = await WidgetService.buildCardImageStrip(
        _memo('m3', paths),
        dir.path,
      );
      final strip = img.decodeImage(
        File('${dir.path}/$stripPath').readAsBytesSync(),
      )!;

      // Same source image in every tile: the last one carries the "+N"
      // overlay, so its corner is darker than the first tile's.
      final first = strip.getPixel(20, 20);
      final last = strip.getPixel(640 - 20, 20);
      final firstLuma = first.r + first.g + first.b;
      final lastLuma = last.r + last.g + last.b;
      expect(lastLuma < firstLuma, isTrue);
    });
  });

  testWidgets('the strip is reused until the images change', (tester) async {
    await tester.runAsync(() async {
      final first = 'attachments/m4/a.jpg';
      await service.storeDownloaded(relativePath: first, bytes: _jpeg());
      final memo = _memo('m4', [first]);

      final path = await WidgetService.buildCardImageStrip(memo, dir.path);
      final file = File('${dir.path}/$path');
      final modified = file.lastModifiedSync();

      final again = await WidgetService.buildCardImageStrip(memo, dir.path);
      expect(again, path);
      expect(file.lastModifiedSync(), modified);

      final second = 'attachments/m4/b.jpg';
      await service.storeDownloaded(
        relativePath: second,
        bytes: _jpeg(red: 60),
      );
      final changed = await WidgetService.buildCardImageStrip(
        _memo('m4', [first, second]),
        dir.path,
      );
      expect(changed, isNot(path));
      // The strip of the old list is gone; the new one is there.
      expect(file.existsSync(), isFalse);
      expect(File('${dir.path}/$changed').existsSync(), isTrue);
    });
  });

  testWidgets('a note whose files are missing has no strip', (tester) async {
    await tester.runAsync(() async {
      final path = await WidgetService.buildCardImageStrip(
        _memo('m5', ['attachments/m5/gone.jpg']),
        dir.path,
      );
      expect(path, isNull);
    });
  });
}
