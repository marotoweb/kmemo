// test/docx_export_image_test.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/services/docx_export_service.dart';

/// A PNG header is enough for the builder: it only copies the bytes and records
/// the extension, it never decodes the image.
DocxImage _image(String extension, {int width = 100, int height = 50}) {
  final signature = extension == 'png'
      ? const [0x89, 0x50, 0x4E, 0x47]
      : const [0xFF, 0xD8, 0xFF, 0xE0];
  return DocxImage(
    bytes: Uint8List.fromList([...signature, 1, 2, 3]),
    extension: extension,
    width: width,
    height: height,
  );
}

void main() {
  test('the note images are embedded and referenced by the document', () {
    final bytes = DocxExportService.buildDocx(
      sections: [
        DocxSection(
          title: 'Nota',
          body: 'texto',
          images: [_image('png'), _image('jpg', width: 2000, height: 1000)],
        ),
      ],
    );
    final archive = ZipDecoder().decodeBytes(bytes);

    final png = archive.findFile('word/media/image1.png');
    final jpg = archive.findFile('word/media/image2.jpg');
    expect(png, isNotNull);
    expect(jpg, isNotNull);
    expect(List<int>.from(png!.content as List), _image('png').bytes);

    final document = utf8.decode(
      List<int>.from(archive.findFile('word/document.xml')!.content as List),
    );
    expect(document, contains('r:embed="rIdImg1"'));
    expect(document, contains('r:embed="rIdImg2"'));
    // The large image is scaled down, so its extent is not the full 2000 px.
    expect(document, contains('<wp:extent cx="4572000"'));

    final rels = utf8.decode(
      List<int>.from(
        archive.findFile('word/_rels/document.xml.rels')!.content as List,
      ),
    );
    expect(rels, contains('Target="media/image1.png"'));
    expect(rels, contains('Target="media/image2.jpg"'));

    final types = utf8.decode(
      List<int>.from(archive.findFile('[Content_Types].xml')!.content as List),
    );
    expect(types, contains('Extension="png" ContentType="image/png"'));
    expect(types, contains('Extension="jpg" ContentType="image/jpeg"'));
  });

  test('a note without images adds no media parts', () {
    final bytes = DocxExportService.buildDocx(
      sections: const [DocxSection(title: 'Nota', body: 'texto')],
    );
    final archive = ZipDecoder().decodeBytes(bytes);
    expect(archive.files.any((f) => f.name.startsWith('word/media/')), isFalse);
    final types = utf8.decode(
      List<int>.from(archive.findFile('[Content_Types].xml')!.content as List),
    );
    expect(types, isNot(contains('ContentType="image/')));
  });
}
