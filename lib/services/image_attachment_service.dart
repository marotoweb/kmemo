// lib/services/image_attachment_service.dart

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// What went wrong while importing an image.
enum ImageAttachmentError { unsupported, tooLarge, unreadable }

class ImageAttachmentException implements Exception {
  const ImageAttachmentException(this.error);

  final ImageAttachmentError error;
}

/// Dimensions and format of a picked file, read from its header.
class ImageProbe {
  const ImageProbe({
    required this.width,
    required this.height,
    required this.isPng,
  });

  final int width;
  final int height;
  final bool isPng;
}

/// An image already stored inside the app.
class ImportedImage {
  const ImportedImage({
    required this.relativePath,
    required this.width,
    required this.height,
  });

  /// Path stored in `Memos.imageAttachments`, relative to the app support
  /// folder so it survives a move of the app data and can travel in the sync
  /// payload.
  final String relativePath;
  final int width;
  final int height;
}

/// Imports images into the app: validates, sanitises with a re-encode and
/// stores the result with a thumbnail.
///
/// Every image is decoded and re-encoded even when it is not resized: the
/// re-encode is what strips EXIF (GPS, device, date) and any other metadata.
/// The original file is never stored. See the image pipeline rules in the
/// developer guide.
class ImageAttachmentService {
  static const int maxFileBytes = 50 * 1024 * 1024;
  static const int maxPixels = 24 * 1000 * 1000;

  /// Long side of the local preview file, in pixels. It is what the lists
  /// decode, so it has to cover a card tile on a high-density screen without
  /// stretching the full photo.
  static const int thumbnailSide = 640;
  static const int jpegQuality = 85;
  static const int thumbnailQuality = 85;

  static const List<int> _pngSignature = <int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
  ];

  /// [baseDir] overrides the app support folder, which the widget preview and
  /// the tests use to point at a folder of their own (the sync of two devices
  /// in one process would otherwise share the same path).
  ImageAttachmentService({String? baseDir}) : _baseDir = baseDir;

  final Uuid _uuid = const Uuid();
  String? _baseDir;

  /// Folder that holds the attachments, shared with the widgets and the cards.
  ///
  /// The first instance that resolves it publishes it here, so a card can turn
  /// a stored path into an absolute one without awaiting anything during a
  /// build.
  static String? sharedBaseDir;

  /// Resolves and caches the folder that holds the attachments.
  Future<String> ensureBaseDir() async {
    return _baseDir ??= sharedBaseDir ??=
        (await getApplicationSupportDirectory()).path;
  }

  /// Absolute path for a value stored in `Memos.imageAttachments`.
  ///
  /// Older values may be absolute paths; they are returned untouched.
  String resolve(String stored) {
    final base = _baseDir ?? sharedBaseDir;
    if (p.isAbsolute(stored) || base == null) return stored;
    return p.join(base, stored);
  }

  /// Absolute path of the thumbnail that belongs to [stored].
  String thumbnailPath(String stored) {
    final absolute = resolve(stored);
    final extension = p.extension(absolute);
    if (extension.isEmpty) return '${absolute}_thumb.jpg';
    return '${absolute.substring(0, absolute.length - extension.length)}'
        '_thumb.jpg';
  }

  /// Reads the dimensions from the file header without decoding the pixels.
  Future<ImageProbe> probe(String path) async {
    final bytes = await _read(path);
    return _probeBytes(bytes);
  }

  /// The image format of [bytes], from its header: `jpg`, `png`, or null when
  /// it is neither.
  ///
  /// Used after a download, where the remote file name is neutral
  /// (`<id>.kmi` or `<id>.kma`) and the real format is only known from the bytes.
  static String? extensionFor(List<int> bytes) {
    if (_hasPngSignature(bytes)) return 'png';
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }
    return null;
  }

  /// Stores an image downloaded from the remote storage, with its thumbnail.
  ///
  /// [relativePath] is the value the note already carries, so the file lands
  /// exactly where the note looks for it. This matters for a duplicate or a
  /// conflict copy: their paths keep the folder of the note the image was
  /// imported for, which is not their own uuid. Writing the file under the
  /// note's own uuid would leave the reference pointing at nothing and the
  /// download would repeat on every cycle.
  ///
  /// Only the full file travels between devices, so the thumbnail is built
  /// here. A path outside the attachments folder is rejected: it comes from a
  /// remote payload.
  Future<String> storeDownloaded({
    required String relativePath,
    required List<int> bytes,
  }) async {
    final base = await ensureBaseDir();
    final attachmentsRoot = p.normalize(p.join(base, 'attachments'));
    var stored = p.normalize(relativePath);
    if (!p.isWithin(attachmentsRoot, p.normalize(p.join(base, stored))) ||
        p.isAbsolute(stored)) {
      throw const ImageAttachmentException(ImageAttachmentError.unsupported);
    }
    if (p.extension(stored).isEmpty) {
      final extension = extensionFor(bytes);
      if (extension == null) {
        throw const ImageAttachmentException(ImageAttachmentError.unsupported);
      }
      stored = '$stored.$extension';
    }

    final absolute = p.join(base, stored);
    await Directory(p.dirname(absolute)).create(recursive: true);
    await File(absolute).writeAsBytes(bytes, flush: true);
    try {
      final decoded = await _decode(Uint8List.fromList(bytes));
      try {
        final thumb = _thumbnail(decoded);
        await File(thumbnailPath(stored)).writeAsBytes(
          Uint8List.fromList(img.encodeJpg(thumb, quality: thumbnailQuality)),
          flush: true,
        );
      } finally {
        decoded.clear();
      }
    } catch (_) {
      // An image without a thumbnail is still shown by the viewer.
    }
    return stored;
  }

  /// Raw bytes of a stored image, for the upload.
  Future<Uint8List> readStored(String stored) async {
    return File(resolve(stored)).readAsBytes();
  }

  /// Validates, re-encodes and stores the image of [sourcePath].
  ///
  /// [resize] is decided by the caller from the settings and from the dialog,
  /// so this method never asks anything. When the image fits the maximum side
  /// the value is ignored.
  Future<ImportedImage> import({
    required String sourcePath,
    required String memoUuid,
    required int maxSide,
    required bool resize,
  }) async {
    final bytes = await _read(sourcePath);
    final probe = _probeBytes(bytes);
    final isPng = probe.isPng;

    // The header is not a reliable shape for a rotated image, so the decoder
    // gets one side only and the maximum is enforced on the decoded image.
    final decoded = await _decode(bytes, maxSide: resize ? maxSide : null);
    try {
      final encoded = isPng
          ? Uint8List.fromList(img.encodePng(decoded))
          : Uint8List.fromList(img.encodeJpg(decoded, quality: jpegQuality));
      final thumb = _thumbnail(decoded);
      final thumbBytes = Uint8List.fromList(
        img.encodeJpg(thumb, quality: thumbnailQuality),
      );

      final base = await ensureBaseDir();
      final folder = Directory(p.join(base, 'attachments', memoUuid));
      await folder.create(recursive: true);

      final id = _uuid.v4();
      final extension = isPng ? 'png' : 'jpg';
      final fileName = '$id.$extension';
      final absolute = p.join(folder.path, fileName);
      await File(absolute).writeAsBytes(encoded, flush: true);
      await File(
        p.join(folder.path, '${id}_thumb.jpg'),
      ).writeAsBytes(thumbBytes, flush: true);

      return ImportedImage(
        relativePath: p.join('attachments', memoUuid, fileName),
        width: decoded.width,
        height: decoded.height,
      );
    } finally {
      // The image package object holds the pixel buffer.
      decoded.clear();
    }
  }

  /// Removes every stored attachment.
  ///
  /// Used by the danger zone, where every local note disappears at once.
  Future<void> clearAll() async {
    try {
      final base = await ensureBaseDir();
      await Directory(p.join(base, 'attachments')).delete(recursive: true);
    } catch (_) {
      // Nothing stored yet, or the platform has no path provider (tests).
    }
  }

  /// Removes the image and its thumbnail.
  Future<void> delete(String stored) async {
    for (final file in <String>[resolve(stored), thumbnailPath(stored)]) {
      try {
        await File(file).delete();
      } catch (_) {
        // Already gone, or no permission: the note must still save.
      }
    }
  }

  Future<Uint8List> _read(String path) async {
    final file = File(path);
    try {
      if (await file.length() > maxFileBytes) {
        throw const ImageAttachmentException(ImageAttachmentError.tooLarge);
      }
      return await file.readAsBytes();
    } on ImageAttachmentException {
      rethrow;
    } catch (_) {
      throw const ImageAttachmentException(ImageAttachmentError.unreadable);
    }
  }

  ImageProbe _probeBytes(Uint8List bytes) {
    final isPng = _hasPngSignature(bytes);
    final isJpeg =
        bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF;
    if (!isPng && !isJpeg) {
      throw const ImageAttachmentException(ImageAttachmentError.unsupported);
    }

    final decoder = img.findDecoderForData(bytes);
    final info = decoder?.startDecode(bytes);
    if (decoder == null || info == null) {
      throw const ImageAttachmentException(ImageAttachmentError.unsupported);
    }
    // Animated files are rejected: a note image is a still image, and the
    // re-encode would silently keep only the first frame.
    if (info.numFrames > 1) {
      throw const ImageAttachmentException(ImageAttachmentError.unsupported);
    }
    if (info.width * info.height > maxPixels) {
      throw const ImageAttachmentException(ImageAttachmentError.tooLarge);
    }

    // The header keeps the stored shape, which a rotated image transposes. The
    // engine applies that rotation when it decodes, so the probe reports the
    // shape the user sees and the dialog can name the real dimensions.
    var width = info.width;
    var height = info.height;
    if (isJpeg) {
      final orientation = img.decodeJpgExif(bytes)?.imageIfd.orientation ?? 1;
      if (orientation >= 5 && orientation <= 8) {
        final storedWidth = width;
        width = height;
        height = storedWidth;
      }
    }
    return ImageProbe(width: width, height: height, isPng: isPng);
  }

  static bool _hasPngSignature(List<int> bytes) {
    if (bytes.length < _pngSignature.length) return false;
    for (var i = 0; i < _pngSignature.length; i++) {
      if (bytes[i] != _pngSignature[i]) return false;
    }
    return true;
  }

  /// Decodes [bytes] with the EXIF orientation applied, never forcing the
  /// aspect ratio.
  ///
  /// Only one side is given to the engine: with both, it scales the image to
  /// exactly those dimensions, and a rotated image, whose decoded shape is the
  /// transpose of its header, comes out stretched. The single side is the
  /// width; a portrait image can still exceed [maxSide] on the height, so the
  /// result is reduced once more after the decode.
  ///
  /// [maxSide] null keeps the original resolution.
  Future<img.Image> _decode(Uint8List bytes, {int? maxSide}) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: maxSide,
      allowUpscaling: false,
    );
    try {
      final frame = await codec.getNextFrame();
      final image = frame.image;
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        if (data == null) {
          throw const ImageAttachmentException(
            ImageAttachmentError.unsupported,
          );
        }
        final decoded = img.Image.fromBytes(
          width: image.width,
          height: image.height,
          bytes: data.buffer,
          bytesOffset: data.offsetInBytes,
          numChannels: 4,
          order: img.ChannelOrder.rgba,
        );
        if (maxSide == null) return decoded;

        final longest = decoded.width > decoded.height
            ? decoded.width
            : decoded.height;
        if (longest <= maxSide) return decoded;

        final resized = img.copyResize(
          decoded,
          width: decoded.width >= decoded.height ? maxSide : null,
          height: decoded.height > decoded.width ? maxSide : null,
          interpolation: img.Interpolation.average,
        );
        decoded.clear();
        return resized;
      } finally {
        image.dispose();
      }
    } catch (_) {
      throw const ImageAttachmentException(ImageAttachmentError.unsupported);
    } finally {
      codec.dispose();
    }
  }

  img.Image _thumbnail(img.Image source) {
    final longest = source.width > source.height ? source.width : source.height;
    if (longest <= thumbnailSide) return source;
    // One side only, so the ratio never depends on rounding.
    return img.copyResize(
      source,
      width: source.width >= source.height ? thumbnailSide : null,
      height: source.height > source.width ? thumbnailSide : null,
      interpolation: img.Interpolation.average,
    );
  }
}
