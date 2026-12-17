// lib/services/memo_serialization.dart

import 'dart:convert';

import '../database/database.dart';
import 'encryption_service.dart';
import 'storage_repository.dart';

/// Serialises a timestamp as an unambiguous UTC instant.
///
/// `DateTime.toIso8601String()` omits the offset for a local `DateTime`, so a
/// device in UTC+1 and a server in UTC used to write values that could not be
/// compared. New payloads always end with `Z`; the reader still accepts the
/// legacy offset-less form (interpreted as local time by `DateTime.parse`).
String _isoUtc(DateTime value) => value.toUtc().toIso8601String();

/// Parses a timestamp from a remote payload and normalises it to UTC.
DateTime _parseUtc(Object? value) => DateTime.parse(value as String).toUtc();

/// Version of the remote payload format this build writes.
///
/// A payload without the key was written by a client that predates the marker,
/// so its schema is 0. A higher number means a newer kMemo wrote the file: this
/// build reads it and keeps every part it does not know, but it does not publish
/// over it (see [MemoProvider]).
const int remotePayloadSchema = 1;

/// Extension of a note payload in the remote folder: `<uuid>.json`.
///
/// The suffix names the kind of file, not its state: a note is `.json` whether
/// it is encrypted or not. The passphrase can change at any time, and renaming
/// every note on the server when it does would be a mass operation the backends
/// do not need. The payload's magic bytes say whether the file is encrypted.
const String remoteNoteSuffix = '.json';

/// The remote file name of a note: `<uuid>.json`.
String remoteNoteName(String uuid) => '$uuid$remoteNoteSuffix';

/// The note uuid carried by a remote file name, or null when [name] is not a
/// note payload.
String? noteUuidFromRemoteName(String name) {
  if (!name.endsWith(remoteNoteSuffix)) return null;
  final uuid = name.substring(0, name.length - remoteNoteSuffix.length);
  return uuid.isEmpty ? null : uuid;
}

const Set<String> _knownPayloadKeys = {
  'schema',
  'memo',
  'blocks',
  'syncedAt',
  'tombstone',
  'deletedAt',
};

const Set<String> _knownMemoKeys = {
  'uuid',
  'title',
  'createdAt',
  'updatedAt',
  'colorIndex',
  'bgImageIndex',
  'imageAttachments',
  'audioAttachments',
  'linkAttachments',
  'removedLinkPreviews',
  'tags',
  'isArchived',
  'isDeleted',
  'isPinned',
  // Local-only bookkeeping an old client may still write into the payload.
  'isSynced',
  'remoteFileId',
};

const Set<String> _knownBlockKeys = {
  'uuid',
  'type',
  'content',
  'sortOrder',
  'isDeleted',
};

/// The parts of a remote payload this build does not know.
///
/// Stored next to the note and merged back when it is written again, so a field
/// or a block type added by a newer kMemo survives a round trip through this
/// one. Without it, a client rewrote the payload from the fields it knew and
/// silently dropped the rest: a note created on 0.3.4 and edited on 0.3.3 lost
/// its images from the payload the same way.
///
/// Shape: `{"top": {...}, "memo": {...}, "blocks": {"<uuid>": {"type": "...", "keys": {...}}}}`.
Map<String, dynamic> extractPayloadExtras(Map<String, dynamic> payload) {
  final top = <String, dynamic>{};
  payload.forEach((key, value) {
    if (!_knownPayloadKeys.contains(key)) top[key] = value;
  });

  final memo = <String, dynamic>{};
  final memoMap = payload['memo'];
  if (memoMap is Map) {
    memoMap.forEach((key, value) {
      if (key is String && !_knownMemoKeys.contains(key)) memo[key] = value;
    });
  }

  final blocks = <String, dynamic>{};
  final blockList = payload['blocks'];
  if (blockList is List) {
    for (final raw in blockList) {
      if (raw is! Map) continue;
      final uuid = raw['uuid'];
      if (uuid is! String || uuid.isEmpty) continue;
      final keys = <String, dynamic>{};
      raw.forEach((key, value) {
        if (key is String && !_knownBlockKeys.contains(key)) keys[key] = value;
      });
      final type = raw['type'];
      if (type is String || keys.isNotEmpty) {
        blocks[uuid] = {
          if (type is String) 'type': type,
          if (keys.isNotEmpty) 'keys': keys,
        };
      }
    }
  }

  return {'top': top, 'memo': memo, 'blocks': blocks};
}

/// Reads the extras stored next to a note, tolerating a damaged value.
Map<String, dynamic> decodePayloadExtras(String? raw) {
  if (raw == null || raw.isEmpty) return const {};
  try {
    final decoded = jsonDecode(raw);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : const {};
  } catch (_) {
    return const {};
  }
}

/// Serialises [extras] for the `remote_extras` column.
///
/// Returns null when there is nothing to keep, so a note this build fully
/// understands does not pay for an empty object.
String? encodePayloadExtras(Map<String, dynamic> extras) {
  bool isEmpty(Object? value) => value is! Map || value.isEmpty;
  if (isEmpty(extras['top']) &&
      isEmpty(extras['memo']) &&
      isEmpty(extras['blocks'])) {
    return null;
  }
  return jsonEncode(extras);
}

/// Combines the unknown parts of two payloads, [incoming] winning.
///
/// Used when a payload written by an older client arrives for a note this
/// device already read from a newer one: the old client could not have removed
/// the fields it never knew, so they are kept. Block entries are pruned to the
/// blocks the incoming note still has, and their unknown keys are merged.
Map<String, dynamic> mergePayloadExtras(
  Map<String, dynamic> stored,
  Map<String, dynamic> incoming,
) {
  Map<String, dynamic> mergeMaps(Object? first, Object? second) => {
    if (first is Map) ...Map<String, dynamic>.from(first),
    if (second is Map) ...Map<String, dynamic>.from(second),
  };

  final blocks = <String, dynamic>{};
  final incomingBlocks = incoming['blocks'];
  if (incomingBlocks is Map) {
    final storedBlocks = stored['blocks'];
    incomingBlocks.forEach((uuid, value) {
      if (uuid is! String || value is! Map) return;
      final storedValue = storedBlocks is Map ? storedBlocks[uuid] : null;
      final type =
          value['type'] ?? (storedValue is Map ? storedValue['type'] : null);
      final keys = mergeMaps(
        storedValue is Map ? storedValue['keys'] : null,
        value['keys'],
      );
      blocks[uuid] = {
        if (type is String) 'type': type,
        if (keys.isNotEmpty) 'keys': keys,
      };
    });
  }

  return {
    'top': mergeMaps(stored['top'], incoming['top']),
    'memo': mergeMaps(stored['memo'], incoming['memo']),
    'blocks': blocks,
  };
}

/// Re-keys the block entries of [extras] for a copy whose blocks have new uuids.
///
/// A duplicate or a conflict copy keeps the unknown parts of the original, so a
/// block type added by a newer kMemo survives being copied here.
String? remapBlockExtras(String? extras, Map<String, String> oldToNew) {
  final decoded = decodePayloadExtras(extras);
  final blocks = decoded['blocks'];
  if (blocks is! Map) return extras;
  final remapped = <String, dynamic>{};
  blocks.forEach((oldUuid, value) {
    final newUuid = oldToNew[oldUuid];
    if (newUuid != null) remapped[newUuid] = value;
  });
  return encodePayloadExtras({
    'top': decoded['top'] ?? const {},
    'memo': decoded['memo'] ?? const {},
    'blocks': remapped,
  });
}

/// Remote payload shared by every storage backend.
///
/// kDrive and WebDAV must write exactly the same format, so a note exported to
/// one backend can be pulled back by the other one (and the pull path, which
/// derives the note uuid from the file name, keeps working).
///
/// Everything this build does not know, stored in [Memo.remoteExtras], is put
/// back into the payload: a field or a block type added by a newer kMemo must
/// not disappear because the note passed through this one.
Map<String, dynamic> buildRemoteMemoPayload(
  Memo memo,
  List<Block> blocks, {
  List<String> tags = const [],
}) {
  final extras = decodePayloadExtras(memo.remoteExtras);
  final memoMap = <String, dynamic>{
    'uuid': memo.uuid,
    'title': memo.title,
    'createdAt': _isoUtc(memo.createdAt),
    'updatedAt': _isoUtc(memo.updatedAt),
    'colorIndex': memo.colorIndex,
    'bgImageIndex': memo.bgImageIndex,
    'imageAttachments': memo.imageAttachments,
    'audioAttachments': memo.audioAttachments,
    'linkAttachments': memo.linkAttachments,
    'removedLinkPreviews': memo.removedLinkPreviews,
    // Always written, even when empty: a client that removes the last tag has
    // to publish the empty list, or an older client would keep the tags it
    // still had in its extras.
    'tags': tags,
    'isArchived': memo.isArchived,
    'isDeleted': memo.isDeleted,
    'isPinned': memo.isPinned,
  };
  final extraMemo = extras['memo'];
  if (extraMemo is Map) {
    extraMemo.forEach((key, value) {
      if (key is String && !memoMap.containsKey(key)) memoMap[key] = value;
    });
  }

  final extraBlocks = extras['blocks'];
  final payload = <String, dynamic>{
    'schema': remotePayloadSchema,
    'memo': memoMap,
    'blocks': blocks
        .map(
          (b) =>
              _blockPayload(b, extraBlocks is Map ? extraBlocks[b.uuid] : null),
        )
        .toList(),
    'syncedAt': _isoUtc(DateTime.now()),
  };
  final extraTop = extras['top'];
  if (extraTop is Map) {
    extraTop.forEach((key, value) {
      if (key is String && !payload.containsKey(key)) payload[key] = value;
    });
  }
  return payload;
}

Map<String, dynamic> _blockPayload(Block block, Object? extras) {
  final payload = <String, dynamic>{
    'uuid': block.uuid,
    'type': _restoredBlockType(block, extras),
    'content': block.content,
    'sortOrder': block.sortOrder,
    'isDeleted': block.isDeleted,
  };
  if (extras is Map) {
    final keys = extras['keys'];
    if (keys is Map) {
      keys.forEach((key, value) {
        if (key is String && !payload.containsKey(key)) payload[key] = value;
      });
    }
  }
  return payload;
}

/// Type name to write for [block].
///
/// A block type added by a newer kMemo is read as text here (the enum has no
/// such value). Writing it back as text would destroy the block for every newer
/// client, so the original name is restored from the extras.
String _restoredBlockType(Block block, Object? extras) {
  if (extras is Map) {
    final raw = extras['type'];
    if (raw is String &&
        raw != block.type.name &&
        blockTypeFromName(raw) == block.type) {
      return raw;
    }
  }
  return block.type.name;
}

/// Builds the payload that replaces a permanently deleted note.
///
/// The folder is the only channel between devices, so a deletion has to be
/// published as content: removing the file would be invisible to every device
/// that still holds the note, and the first one to sync would upload it back.
///
/// The payload keeps a `memo` object (flagged as deleted, with the deletion
/// time as its timestamp), so a client that does not know about tombstones
/// reads it as a note sitting in the trash instead of failing. `tombstone` and
/// `deletedAt` are what the current client reads to delete the note for good.
Map<String, dynamic> buildTombstonePayload(String uuid, DateTime deletedAt) {
  final moment = deletedAt.toUtc();
  final memo = Memo(
    uuid: uuid,
    title: '',
    createdAt: moment,
    updatedAt: moment,
    isSynced: true,
    colorIndex: 0,
    bgImageIndex: -1,
    imageAttachments: '[]',
    audioAttachments: '[]',
    linkAttachments: '[]',
    isArchived: false,
    isDeleted: true,
    isPinned: false,
    sortIndex: 0,
  );
  final payload = buildRemoteMemoPayload(memo, const []);
  payload['tombstone'] = true;
  payload['deletedAt'] = _isoUtc(moment);
  return payload;
}

/// Serialises a note for the remote storage, encrypted when the service has a
/// passphrase loaded.
///
/// Throws [StateError] when [encryptionRequired] is true but the passphrase is
/// not loaded: writing the JSON in plain text would leak the note. This is the
/// single place that decides whether a remote copy is encrypted.
List<int> encodeRemoteMemo(
  Memo memo,
  List<Block> blocks, {
  List<String> tags = const [],
  required bool encryptionRequired,
}) {
  return _encode(
    buildRemoteMemoPayload(memo, blocks, tags: tags),
    uuid: memo.uuid,
    encryptionRequired: encryptionRequired,
  );
}

/// Serialises the tombstone of a permanently deleted note.
///
/// Goes through the same encoder as a note, so a folder with encryption on
/// never receives the note's uuid and deletion time in plain text.
List<int> encodeTombstone(
  String uuid,
  DateTime deletedAt, {
  required bool encryptionRequired,
}) {
  return _encode(
    buildTombstonePayload(uuid, deletedAt),
    uuid: uuid,
    encryptionRequired: encryptionRequired,
  );
}

/// Encodes an attachment file (an image) for the remote storage.
///
/// Same rule as the note payload: an encrypted folder never receives a plain
/// file, and a missing passphrase fails the upload instead of publishing the
/// image. A plain file is written as it is, so a reader can sniff its format
/// from the header.
List<int> encodeAttachment(
  List<int> bytes, {
  required bool encryptionRequired,
}) {
  if (encryptionRequired && !EncryptionService.instance.isEnabled) {
    throw StateError(
      'Encryption is enabled but the passphrase is not loaded; '
      'refusing to upload an attachment in plain text',
    );
  }
  return EncryptionService.instance.encryptBytes(bytes);
}

/// Reads an attachment file downloaded from the remote storage.
///
/// Returns the bytes untouched when the file is plain, and null when it is
/// encrypted and cannot be decrypted with the loaded passphrase.
List<int>? decodeAttachment(List<int> bytes) {
  return EncryptionService.instance.tryDecryptBytes(bytes);
}

/// Whether [bytes] carries the header of an encrypted attachment.
bool attachmentLooksEncrypted(List<int> bytes) {
  return EncryptionService.looksEncryptedBytes(bytes);
}

List<int> _encode(
  Map<String, dynamic> payload, {
  required String uuid,
  required bool encryptionRequired,
}) {
  if (encryptionRequired && !EncryptionService.instance.isEnabled) {
    throw StateError(
      'Encryption is enabled but the passphrase is not loaded; '
      'refusing to upload $uuid in plain text',
    );
  }
  return utf8.encode(EncryptionService.instance.encrypt(jsonEncode(payload)));
}

/// Decrypts and parses a downloaded note.
///
/// Returns null when the payload cannot be decrypted (wrong passphrase or
/// corrupted file) or is not valid JSON.
RemoteMemo? decodeRemoteMemo(List<int> bytes) {
  if (bytes.isEmpty) return null;
  final raw = utf8.decode(bytes);
  // Remember whether the file was encrypted before trying to read it: the
  // caller re-uploads a downloaded note only when this differs from the
  // backend's current setting.
  final wasEncrypted = EncryptionService.looksEncrypted(raw);
  final decrypted = EncryptionService.instance.tryDecrypt(raw);
  if (decrypted == null) return null;

  try {
    final payload = jsonDecode(decrypted) as Map<String, dynamic>;
    return decodeRemoteMemoPayload(payload, wasEncrypted: wasEncrypted);
  } catch (_) {
    return null;
  }
}

/// Parses a payload map that is already decrypted.
///
/// The local backup carries the same note shape inside its manifest, so it
/// reads a note through this function instead of starting a sync session.
RemoteMemo? decodeRemoteMemoPayload(
  Map<String, dynamic> payload, {
  bool wasEncrypted = false,
}) {
  try {
    final memoMap = payload['memo'] as Map<String, dynamic>;
    final remoteUpdatedAt = _parseUtc(memoMap['updatedAt']);
    final rawSchema = payload['schema'];
    final schema = rawSchema is num ? rawSchema.toInt() : 0;
    // Everything this build cannot read is kept next to the note and merged
    // back on the next upload, so a newer version's field is not lost.
    final extras = extractPayloadExtras(payload);
    final memo = Memo(
      uuid: memoMap['uuid'] as String,
      title: memoMap['title'] as String? ?? '',
      createdAt: _parseUtc(memoMap['createdAt']),
      updatedAt: remoteUpdatedAt,
      isSynced: memoMap['isSynced'] as bool? ?? false,
      colorIndex: memoMap['colorIndex'] as int? ?? 0,
      bgImageIndex: memoMap['bgImageIndex'] as int? ?? -1,
      isArchived: memoMap['isArchived'] as bool? ?? false,
      isDeleted: memoMap['isDeleted'] as bool? ?? false,
      isPinned: memoMap['isPinned'] as bool? ?? false,
      sortIndex: 0, // manual order is local to the device
      remoteFileId: memoMap['remoteFileId'] as String?,
      // The downloaded payload is the remote revision this device now knows.
      // The caller fills in the file's modified time after saving.
      remoteUpdatedAt: remoteUpdatedAt,
      imageAttachments: memoMap['imageAttachments'] as String? ?? '[]',
      audioAttachments: memoMap['audioAttachments'] as String? ?? '[]',
      linkAttachments: memoMap['linkAttachments'] as String? ?? '[]',
      removedLinkPreviews: memoMap['removedLinkPreviews'] as String?,
      remoteSchema: schema,
      remoteExtras: encodePayloadExtras(extras),
    );

    final blocksList = (payload['blocks'] as List<dynamic>?) ?? [];
    final blocks = blocksList.map((b) {
      final bm = b as Map<String, dynamic>;
      return Block(
        id: 0,
        uuid: bm['uuid'] as String,
        memoUuid: memo.uuid,
        type: blockTypeFromName(bm['type'] as String?),
        content: Map<String, dynamic>.from(bm['content'] as Map? ?? {}),
        sortOrder: bm['sortOrder'] as int? ?? 0,
        isDeleted: bm['isDeleted'] as bool? ?? false,
      );
    }).toList();

    final tags = <String>[];
    final rawTags = memoMap['tags'];
    if (rawTags is List) {
      for (final raw in rawTags) {
        if (raw is String && raw.trim().isNotEmpty) {
          tags.add(raw.trim());
        } else if (raw is Map && raw['id'] is String) {
          // Tolerates an object-shaped id from an intermediate build.
          tags.add((raw['id'] as String).trim());
        }
      }
    }

    return RemoteMemo(
      memo: memo,
      blocks: blocks,
      tags: tags,
      wasEncrypted: wasEncrypted,
      tombstone: payload['tombstone'] == true,
      deletedAt: payload['deletedAt'] == null
          ? null
          : _parseUtc(payload['deletedAt']),
      schema: schema,
    );
  } catch (_) {
    return null;
  }
}

/// Parses the block type stored in the remote payload.
BlockType blockTypeFromName(String? name) {
  return BlockType.values.firstWhere(
    (t) => t.name == name,
    orElse: () => BlockType.text,
  );
}
