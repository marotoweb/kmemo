// lib/services/backup_service.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;

import '../database/database.dart';
import 'encryption_service.dart';
import 'memo_serialization.dart';
import 'storage_repository.dart';

/// Version of the `.kmbak` format written by this build.
///
/// A file with a higher number was written by a newer kMemo and is refused:
/// this build cannot promise it understood every field. A lower number is read
/// for as long as the format stays compatible.
const int backupFormatVersion = 1;

const String backupFormatName = 'kmbak';
const String backupManifestName = 'manifest.json';

/// Prefix of the image entries inside the zip. A path after it is the value the
/// note already stores in `imageAttachments` (`attachments/<memo>/<id>.jpg`).
const String backupImagesPrefix = 'images/';

/// Upper bound for a file this build will open, so a hostile or accidental file
/// cannot exhaust the phone's memory.
const int backupMaxFileBytes = 200 * 1024 * 1024;

enum BackupError {
  passphraseRequired,
  wrongPassphrase,
  notABackup,
  newerVersion,
  corrupt,
  tooLarge,
}

/// A `.kmbak` that could not be read, with the reason the screen shows.
class BackupException implements Exception {
  const BackupException(this.error);

  final BackupError error;

  @override
  String toString() => 'BackupException(${error.name})';
}

/// A decoded `.kmbak`, before or after the import.
class BackupData {
  BackupData({
    required this.exportedAt,
    required this.appVersion,
    required this.notes,
    required this.tags,
    required this.images,
    required this.encrypted,
  });

  final DateTime exportedAt;
  final String appVersion;
  final List<RemoteMemo> notes;
  final List<Tag> tags;

  /// Image bytes by the relative path the notes carry.
  final Map<String, Uint8List> images;

  /// Whether the zip was wrapped in the `KMEMO1` envelope.
  final bool encrypted;

  int get noteCount => notes.length;
  int get imageCount => images.length;
}

/// What an import changed, for the message shown afterwards.
class BackupImportSummary {
  const BackupImportSummary({
    required this.notes,
    required this.copies,
    required this.images,
    required this.tags,
  });

  /// Notes written, including the copies.
  final int notes;

  /// Notes that already existed and were added as a new note instead.
  final int copies;

  /// Image files written.
  final int images;

  /// Tag definitions created on this device.
  final int tags;
}

/// One `iv:ciphertext`-free file format for the local backup.
///
/// The file is a zip with a JSON manifest and the image files, so a large
/// library does not grow by a third the way base64 inside JSON would. With a
/// passphrase the whole zip is wrapped in the `KMEMO1` envelope: the file is no
/// longer a readable zip and even the file names stay hidden.
class BackupService {
  const BackupService();

  /// Builds the file. [images] maps the relative path stored in the note to
  /// the bytes of the file.
  ///
  /// An empty or null [passphrase] writes a plain zip. A passphrase that is
  /// only spaces is refused: it would look like an encrypted copy that nothing
  /// can open.
  static Future<Uint8List> build({
    required List<RemoteMemo> notes,
    required List<Tag> tags,
    required Map<String, Uint8List> images,
    String? passphrase,
    String? appVersion,
    DateTime? now,
  }) async {
    final version = appVersion ?? (await PackageInfo.fromPlatform()).version;
    final exportedAt = (now ?? DateTime.now()).toUtc();

    final manifest = <String, dynamic>{
      'format': backupFormatName,
      'version': backupFormatVersion,
      'appVersion': version,
      'exportedAt': exportedAt.toIso8601String(),
      'notes': [
        for (final note in notes)
          buildRemoteMemoPayload(note.memo, note.blocks, tags: note.tags),
      ],
      'tags': [for (final tag in tags) _tagToJson(tag)],
      'images': images.keys.toList(),
    };

    final archive = Archive();
    final manifestBytes = utf8.encode(jsonEncode(manifest));
    archive.addFile(
      ArchiveFile(backupManifestName, manifestBytes.length, manifestBytes),
    );
    for (final entry in images.entries) {
      final name = '$backupImagesPrefix${entry.key}';
      archive.addFile(ArchiveFile(name, entry.value.length, entry.value));
    }

    final encoded = ZipEncoder().encode(archive);
    if (encoded == null) {
      throw StateError('Could not encode the backup');
    }
    final zip = Uint8List.fromList(encoded);
    if (passphrase != null && passphrase.trim().isNotEmpty) {
      return Uint8List.fromList(
        EncryptionService.encryptBytesWith(passphrase, zip),
      );
    }
    return zip;
  }

  /// Reads a `.kmbak`.
  ///
  /// [passphrase] is needed only when the file carries the `KMEMO1` header. The
  /// method throws [BackupException] with the reason, so the screen can show a
  /// specific message instead of "corrupt file" for a wrong passphrase.
  static BackupData decode(Uint8List bytes, {String? passphrase}) {
    if (bytes.length > backupMaxFileBytes) {
      throw const BackupException(BackupError.tooLarge);
    }
    if (bytes.isEmpty) {
      throw const BackupException(BackupError.notABackup);
    }

    var data = bytes;
    var encrypted = false;
    if (EncryptionService.looksEncryptedBytes(data)) {
      encrypted = true;
      if (passphrase == null || passphrase.trim().isEmpty) {
        throw const BackupException(BackupError.passphraseRequired);
      }
      final decrypted = EncryptionService.tryDecryptBytesWith(passphrase, data);
      if (decrypted == null) {
        throw const BackupException(BackupError.wrongPassphrase);
      }
      data = Uint8List.fromList(decrypted);
    }

    if (!looksLikeZip(data)) {
      throw const BackupException(BackupError.notABackup);
    }

    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(data);
    } catch (_) {
      throw const BackupException(BackupError.corrupt);
    }

    final manifestFile = archive.findFile(backupManifestName);
    if (manifestFile == null) {
      throw const BackupException(BackupError.corrupt);
    }

    final Map<String, dynamic> manifest;
    try {
      final raw = manifestFile.content;
      final text = utf8.decode(
        raw is Uint8List ? raw : Uint8List.fromList(raw as List<int>),
      );
      manifest = jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      throw const BackupException(BackupError.corrupt);
    }

    if (manifest['format'] != backupFormatName) {
      throw const BackupException(BackupError.notABackup);
    }
    final version = manifest['version'];
    if (version is! int || version < 1) {
      throw const BackupException(BackupError.corrupt);
    }
    if (version > backupFormatVersion) {
      throw const BackupException(BackupError.newerVersion);
    }

    final notes = <RemoteMemo>[];
    final rawNotes = manifest['notes'];
    if (rawNotes is! List) {
      throw const BackupException(BackupError.corrupt);
    }
    for (final rawNote in rawNotes) {
      if (rawNote is! Map) {
        throw const BackupException(BackupError.corrupt);
      }
      final note = decodeRemoteMemoPayload(Map<String, dynamic>.from(rawNote));
      if (note == null) {
        throw const BackupException(BackupError.corrupt);
      }
      notes.add(note);
    }

    final tags = <Tag>[];
    final rawTags = manifest['tags'];
    if (rawTags is List) {
      for (final rawTag in rawTags) {
        final tag = _tagFromJson(rawTag);
        if (tag == null) {
          throw const BackupException(BackupError.corrupt);
        }
        tags.add(tag);
      }
    }

    final images = <String, Uint8List>{};
    for (final file in archive.files) {
      if (!file.isFile || !file.name.startsWith(backupImagesPrefix)) continue;
      final relative = file.name.substring(backupImagesPrefix.length);
      if (!_isSafeAttachmentPath(relative)) {
        throw const BackupException(BackupError.corrupt);
      }
      final content = file.content;
      images[relative] = content is Uint8List
          ? content
          : Uint8List.fromList(content as List<int>);
    }

    return BackupData(
      exportedAt:
          DateTime.tryParse(manifest['exportedAt'] as String? ?? '')?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      appVersion: manifest['appVersion'] as String? ?? '',
      notes: notes,
      tags: tags,
      images: images,
      encrypted: encrypted,
    );
  }

  /// File name offered for an export: `kmemo-backup-<date>_<time>.kmbak`.
  ///
  /// The time is part of the name so two copies made on the same day do not
  /// overwrite each other. No colon: not every file system accepts one.
  static String suggestedFileName(DateTime now) {
    String two(int value) => value.toString().padLeft(2, '0');
    final stamp =
        '${now.year}-${two(now.month)}-${two(now.day)}_'
        '${two(now.hour)}${two(now.minute)}';
    return 'kmemo-backup-$stamp.kmbak';
  }

  /// Whether [data] starts with the local ZIP header.
  static bool looksLikeZip(List<int> data) {
    return data.length >= 4 &&
        data[0] == 0x50 &&
        data[1] == 0x4B &&
        data[2] == 0x03 &&
        data[3] == 0x04;
  }

  /// A backup image path must stay inside `attachments/`: it comes from a file
  /// the user picked, not from this device.
  static bool _isSafeAttachmentPath(String relative) {
    final normalized = p.normalize(relative);
    if (p.isAbsolute(normalized)) return false;
    final parts = p.split(normalized);
    if (parts.isEmpty || parts.first != 'attachments') return false;
    return !parts.contains('..');
  }

  static Map<String, dynamic> _tagToJson(Tag tag) {
    return <String, dynamic>{
      'id': tag.id,
      'name': tag.name,
      'key': tag.key,
      'color': tag.color,
      'createdAt': tag.createdAt.toUtc().toIso8601String(),
      'changedAt': tag.changedAt.toUtc().toIso8601String(),
      'deletedAt': tag.deletedAt?.toUtc().toIso8601String(),
    };
  }

  static Tag? _tagFromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final name = raw['name'];
    final key = raw['key'];
    if (id is! String || id.isEmpty) return null;
    if (name is! String || name.isEmpty) return null;
    if (key is! String || key.isEmpty) return null;
    final createdAt = DateTime.tryParse(raw['createdAt'] as String? ?? '');
    final changedAt = DateTime.tryParse(raw['changedAt'] as String? ?? '');
    if (createdAt == null || changedAt == null) return null;
    return Tag(
      id: id,
      name: name,
      key: key,
      color: raw['color'] is int ? raw['color'] as int : null,
      createdAt: createdAt.toUtc(),
      changedAt: changedAt.toUtc(),
      deletedAt: DateTime.tryParse(raw['deletedAt'] as String? ?? '')?.toUtc(),
    );
  }
}
