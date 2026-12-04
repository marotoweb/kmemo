// lib/services/docx_export_service.dart

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';

import 'image_attachment_service.dart';

/// An image embedded in the exported document.
class DocxImage {
  final List<int> bytes;

  /// `jpg` or `png`, as detected from the file header.
  final String extension;
  final int width;
  final int height;

  const DocxImage({
    required this.bytes,
    required this.extension,
    required this.width,
    required this.height,
  });
}

/// A single note section inside the exported document.
class DocxSection {
  final String title;
  final String body;
  final List<DocxImage> images;

  const DocxSection({
    required this.title,
    required this.body,
    this.images = const [],
  });
}

/// An image part ready to be referenced from the document.
typedef _ImagePart = ({String id, String target, DocxImage image});

/// Builds minimal but valid .docx (OOXML) files from note content.
///
/// The structure follows the parts Word expects: content types, package
/// relationships, document, styles and doc properties. All XML is encoded as
/// UTF-8 bytes so accented characters are preserved.
class DocxExportService {
  /// Turns a note title into a file name that is safe for every backend.
  ///
  /// Remote folders are addressed by path, so a title containing `/` or `\`
  /// would silently create a subfolder (or escape the notes folder on a
  /// WebDAV server). Characters that are invalid in a file name are replaced
  /// by `-`, runs of separators collapse, and an empty result falls back to
  /// "kMemo".
  static String safeFileName(String title, {String extension = '.docx'}) {
    var name = title
        .replaceAll(RegExp(r'[/\\:*?"<>|]'), '-')
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .replaceAll(RegExp(r'^[.\s]+|[.\s]+$'), '');
    if (name.isEmpty) name = 'kMemo';
    if (name.length > 120) name = name.substring(0, 120).trimRight();
    return '$name$extension';
  }

  static List<int> buildDocx({required List<DocxSection> sections}) {
    final archive = Archive();

    // Every image becomes its own part under word/media, in the same order
    // the sections will reference them.
    final imageParts = <_ImagePart>[];
    var imageIndex = 0;
    for (final section in sections) {
      for (final image in section.images) {
        imageIndex++;
        final target = 'media/image$imageIndex.${image.extension}';
        imageParts.add((id: 'rIdImg$imageIndex', target: target, image: image));
        archive.addFile(
          ArchiveFile('word/$target', image.bytes.length, image.bytes),
        );
      }
    }

    void addXml(String name, String content) {
      final bytes = utf8.encode(content);
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    }

    final extensions = imageParts.map((p) => p.image.extension).toSet();
    addXml('[Content_Types].xml', _contentTypesXml(extensions));
    addXml('_rels/.rels', _relsXml());
    addXml('docProps/core.xml', _corePropsXml(sections));
    addXml('docProps/app.xml', _appXml());
    addXml('word/_rels/document.xml.rels', _documentRelsXml(imageParts));
    addXml('word/document.xml', _documentXml(sections));
    addXml('word/styles.xml', _stylesXml());

    final zipBytes = ZipEncoder().encode(archive);
    return zipBytes ?? [];
  }

  /// Loads the attachments of [paths] for an export.
  ///
  /// Missing files and files that are not a JPEG or PNG are skipped: a note
  /// whose image has not reached this device must still export its text.
  static Future<List<DocxImage>> loadImages(
    ImageAttachmentService service,
    Iterable<String> paths,
  ) async {
    final images = <DocxImage>[];
    for (final stored in paths) {
      try {
        final absolute = service.resolve(stored);
        if (!await File(absolute).exists()) continue;
        final bytes = await service.readStored(stored);
        final extension = ImageAttachmentService.extensionFor(bytes);
        if (extension == null) continue;
        final probe = await service.probe(absolute);
        images.add(
          DocxImage(
            bytes: bytes,
            extension: extension,
            width: probe.width,
            height: probe.height,
          ),
        );
      } catch (_) {
        // Unreadable or not an image: leave it out of the document.
      }
    }
    return images;
  }

  static String _contentTypesXml(Set<String> imageExtensions) {
    final images = StringBuffer();
    if (imageExtensions.contains('jpg')) {
      images.write('  <Default Extension="jpg" ContentType="image/jpeg"/>\n');
    }
    if (imageExtensions.contains('png')) {
      images.write('  <Default Extension="png" ContentType="image/png"/>\n');
    }
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
$images  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
  <Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>
  <Override PartName="/docProps/app.xml" ContentType="application/vnd.openxmlformats-officedocument.extended-properties+xml"/>
  <Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
</Types>''';
  }

  static String _relsXml() {
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/extended-properties" Target="docProps/app.xml"/>
</Relationships>''';
  }

  static String _documentRelsXml(List<_ImagePart> images) {
    final imageRels = StringBuffer();
    for (final image in images) {
      imageRels.write(
        '  <Relationship Id="${image.id}" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" '
        'Target="${image.target}"/>\n',
      );
    }
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
$imageRels</Relationships>''';
  }

  static String _corePropsXml(List<DocxSection> sections) {
    final now = DateTime.now().toUtc().toIso8601String();
    final title = _escapeXml(
      sections.length == 1 && sections.first.title.isNotEmpty
          ? sections.first.title
          : 'kMemo',
    );
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <dc:title>$title</dc:title>
  <dcterms:created xsi:type="dcterms:W3CDTF">$now</dcterms:created>
  <dcterms:modified xsi:type="dcterms:W3CDTF">$now</dcterms:modified>
</cp:coreProperties>''';
  }

  static String _appXml() {
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Properties xmlns="http://schemas.openxmlformats.org/officeDocument/2006/extended-properties" xmlns:vt="http://schemas.openxmlformats.org/officeDocument/2006/docPropsVTypes">
  <Application>kMemo</Application>
  <DocSecurity>0</DocSecurity>
  <ScaleCrop>false</ScaleCrop>
  <LinksUpToDate>false</LinksUpToDate>
  <SharedDoc>false</SharedDoc>
  <HyperlinksChanged>false</HyperlinksChanged>
  <AppVersion>1.0</AppVersion>
</Properties>''';
  }

  static String _stylesXml() {
    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:docDefaults>
    <w:rPrDefault>
      <w:rPr>
        <w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/>
        <w:sz w:val="22"/>
        <w:szCs w:val="22"/>
      </w:rPr>
    </w:rPrDefault>
    <w:pPrDefault>
      <w:pPr>
        <w:spacing w:after="200" w:line="276" w:lineRule="auto"/>
      </w:pPr>
    </w:pPrDefault>
  </w:docDefaults>
  <w:style w:type="paragraph" w:styleId="Normal" w:default="1">
    <w:name w:val="Normal"/>
    <w:pPr><w:spacing w:after="200" w:line="276" w:lineRule="auto"/></w:pPr>
  </w:style>
  <w:style w:type="paragraph" w:styleId="Title">
    <w:name w:val="Title"/>
    <w:pPr><w:spacing w:after="200" w:line="276" w:lineRule="auto"/></w:pPr>
    <w:rPr><w:sz w:val="40"/><w:b/></w:rPr>
  </w:style>
</w:styles>''';
  }

  static String _documentXml(List<DocxSection> sections) {
    final buffer = StringBuffer();
    var imageIndex = 0;
    for (final section in sections) {
      buffer.write(
        '<w:p><w:pPr><w:pStyle w:val="Title"/></w:pPr><w:r><w:t xml:space="preserve">${_escapeXml(section.title)}</w:t></w:r></w:p>',
      );
      for (final line in _escapeXml(section.body).split('\n')) {
        buffer.write(
          '<w:p><w:r><w:t xml:space="preserve">${line.isEmpty ? ' ' : line}</w:t></w:r></w:p>',
        );
      }
      for (final image in section.images) {
        imageIndex++;
        buffer.write(_imageParagraph('rIdImg$imageIndex', image, imageIndex));
      }
      // Blank separator paragraph between notes.
      if (sections.length > 1) {
        buffer.write('<w:p><w:r><w:t xml:space="preserve"> </w:t></w:r></w:p>');
      }
    }

    final bodyXml = buffer.toString();
    const sectPr =
        '<w:sectPr><w:type w:val="nextPage"/><w:pgSz w:w="12240" w:h="15840"/><w:pgMar w:top="1440" w:right="1800" w:bottom="1440" w:left="1800"/></w:sectPr>';

    // sectPr must live inside the w:pPr of the final paragraph.
    String bodyWithSectPr;
    final lastIdx = bodyXml.lastIndexOf('<w:p>');
    if (lastIdx >= 0) {
      const openTag = '<w:p>';
      final insertAt = lastIdx + openTag.length;
      bodyWithSectPr = bodyXml.replaceRange(
        insertAt,
        insertAt,
        '<w:pPr>$sectPr</w:pPr>',
      );
    } else {
      bodyWithSectPr =
          '<w:p><w:pPr>$sectPr</w:pPr><w:r><w:t xml:space="preserve"></w:t></w:r></w:p>';
    }

    return '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">
  <w:body>
    $bodyWithSectPr
  </w:body>
</w:document>''';
  }

  /// A paragraph with one inline image, scaled to fit the page width.
  static String _imageParagraph(String rId, DocxImage image, int index) {
    final (cx, cy) = _imageExtent(image);
    final name = 'image$index.${image.extension}';
    return '<w:p><w:r><w:drawing>'
        '<wp:inline distT="0" distB="0" distL="0" distR="0">'
        '<wp:extent cx="$cx" cy="$cy"/>'
        '<wp:docPr id="$index" name="Imagem $index"/>'
        '<a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
        '<pic:pic>'
        '<pic:nvPicPr><pic:cNvPr id="$index" name="$name"/><pic:cNvPicPr/></pic:nvPicPr>'
        '<pic:blipFill><a:blip r:embed="$rId"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
        '<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm>'
        '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>'
        '</pic:pic>'
        '</a:graphicData></a:graphic>'
        '</wp:inline></w:drawing></w:r></w:p>';
  }

  /// The image size in EMUs (914400 per inch, 9525 per pixel at 96 dpi),
  /// capped so a large photo does not overflow the page.
  static (int, int) _imageExtent(DocxImage image) {
    const maxWidthPx = 480.0;
    const maxHeightPx = 640.0;
    var width = image.width.toDouble();
    var height = image.height.toDouble();
    if (width <= 0 || height <= 0) {
      width = 480;
      height = 360;
    }
    final scale = min(1.0, min(maxWidthPx / width, maxHeightPx / height));
    return ((width * scale * 9525).round(), (height * scale * 9525).round());
  }

  static String _escapeXml(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }
}
