// lib/services/tag_config.dart

import 'dart:convert';

import '../database/database.dart';
import 'encryption_service.dart';

/// One tag as it travels in the shared config file.
class TagConfigEntry {
  final String id;
  final String name;
  final String key;
  final int? color;
  final DateTime createdAt;
  final DateTime changedAt;
  final DateTime? deletedAt;

  const TagConfigEntry({
    required this.id,
    required this.name,
    required this.key,
    required this.color,
    required this.createdAt,
    required this.changedAt,
    this.deletedAt,
  });
}

/// The shared config file (`config.kmcfg`).
///
/// The header is readable before the passphrase is known: it says whether the
/// body is encrypted and which app version is the minimum for this folder. The
/// body holds the tag entries, and is encrypted when the backend encrypts the
/// notes. It is one small file: renaming or recolouring a tag rewrites this
/// file only.
class TagConfig {
  final bool encrypted;
  final List<TagConfigEntry> tags;

  const TagConfig({required this.encrypted, required this.tags});
}

const String kTagConfigFileName = 'config.kmcfg';
const String kTagConfigMinApp = '0.5.0';
const int kTagConfigSchema = 1;

List<int> encodeTagConfig(
  List<Tag> tags, {
  required bool encryptionRequired,
}) {
  if (encryptionRequired && !EncryptionService.instance.isEnabled) {
    throw StateError(
      'Encryption is enabled but the passphrase is not loaded; refusing to '
      'write the tag config in plain text',
    );
  }
  final body = <String, dynamic>{
    'tags': [
      for (final tag in tags)
        {
          'id': tag.id,
          'name': tag.name,
          'key': tag.key,
          'color': tag.color,
          'createdAt': tag.createdAt.toUtc().toIso8601String(),
          'changedAt': tag.changedAt.toUtc().toIso8601String(),
          if (tag.deletedAt != null)
            'deletedAt': tag.deletedAt!.toUtc().toIso8601String(),
        },
    ],
  };
  final bodyText = jsonEncode(body);
  final header = <String, dynamic>{
    'schema': kTagConfigSchema,
    'minApp': kTagConfigMinApp,
    'e2ee': encryptionRequired,
    'body': encryptionRequired
        ? EncryptionService.instance.encrypt(bodyText)
        : body,
  };
  return utf8.encode(jsonEncode(header));
}

/// Whether the readable header of [bytes] says the body is encrypted.
///
/// Lets the sync ask for the passphrase before trying to decode the file.
bool tagConfigRequiresPassphrase(List<int> bytes) {
  try {
    final header = jsonDecode(utf8.decode(bytes));
    return header is Map && header['e2ee'] == true;
  } catch (_) {
    return false;
  }
}

/// Reads a config file, or returns null when it cannot be read (corrupted,
/// wrong passphrase or a newer schema this build does not understand).
TagConfig? decodeTagConfig(List<int> bytes) {
  try {
    final header = jsonDecode(utf8.decode(bytes));
    if (header is! Map) return null;
    final schema = header['schema'];
    if (schema is num && schema.toInt() > kTagConfigSchema) return null;
    final encrypted = header['e2ee'] == true;
    final body = header['body'];
    Object? decodedBody;
    if (encrypted) {
      if (body is! String) return null;
      final plain = EncryptionService.instance.tryDecrypt(body);
      if (plain == null) return null;
      decodedBody = jsonDecode(plain);
    } else {
      decodedBody = body;
    }
    if (decodedBody is! Map) return null;
    final rawTags = decodedBody['tags'];
    if (rawTags is! List) return null;
    final tags = <TagConfigEntry>[];
    for (final raw in rawTags) {
      if (raw is! Map) continue;
      final id = raw['id'];
      final name = raw['name'];
      final key = raw['key'];
      final color = raw['color'];
      final createdAt = raw['createdAt'];
      final changedAt = raw['changedAt'];
      if (id is! String || name is! String || key is! String) continue;
      if (createdAt is! String || changedAt is! String) continue;
      DateTime? deletedAt;
      final rawDeleted = raw['deletedAt'];
      if (rawDeleted is String) {
        deletedAt = DateTime.tryParse(rawDeleted)?.toUtc();
      }
      final created = DateTime.tryParse(createdAt)?.toUtc();
      final changed = DateTime.tryParse(changedAt)?.toUtc();
      if (created == null || changed == null) continue;
      tags.add(
        TagConfigEntry(
          id: id,
          name: name,
          key: key,
          color: color is num ? color.toInt() : null,
          createdAt: created,
          changedAt: changed,
          deletedAt: deletedAt,
        ),
      );
    }
    return TagConfig(encrypted: encrypted, tags: tags);
  } catch (_) {
    return null;
  }
}
