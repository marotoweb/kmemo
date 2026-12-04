// lib/models/attachment_paths.dart

import 'dart:convert';

/// Helpers for the values stored in `Memos.imageAttachments`.
///
/// A stored value is a path relative to the app support folder,
/// `attachments/<memoUuid>/<attachmentId>.jpg` (or `.png`). The attachment id
/// is the file name without the extension: it is what identifies the file on
/// the remote storage (`<attachmentId>.kmi`), so two notes that share an image
/// (a duplicate or a conflict copy) point at the same remote file.
///
/// Kept free of `dart:io` and `dart:ui` so the database and the sync can use it
/// without pulling in the image pipeline.

/// Parses the JSON list stored in `Memos.imageAttachments`.
///
/// A malformed value is treated as an empty list: a note must never fail to
/// load, or to sync, because of one broken column. Entries that do not name a
/// file under `attachments/` are dropped: the list comes from the remote
/// payload, and a malformed or hostile note could point at any file on the
/// device (`../../kmemo.sqlite`, `/etc/passwd`).
List<String> attachmentPathsFromJson(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .where(isSafeAttachmentPath)
        .toList();
  } catch (_) {
    return const [];
  }
}

/// Whether [path] is a file name this app stores under its attachments folder.
///
/// It must be a relative path inside `attachments/`, with no `..` segment and
/// no drive letter or leading separator. Downloading or resolving anything
/// else is never correct: every file starts there.
bool isSafeAttachmentPath(String path) {
  if (path.isEmpty) return false;
  final normalized = path.replaceAll('\\', '/');
  if (normalized.startsWith('/')) return false;
  if (RegExp(r'^[a-zA-Z]:/').hasMatch(normalized)) return false;
  if (!normalized.startsWith('attachments/')) return false;
  return !normalized.split('/').contains('..');
}

/// The attachment id of [stored], or an empty string when it has no name.
String attachmentIdFromPath(String stored) {
  final name = stored.split(RegExp(r'[\\/]')).last;
  final dot = name.lastIndexOf('.');
  if (dot <= 0) return name;
  return name.substring(0, dot);
}

/// The kinds of attachment that live next to the notes on the remote storage.
///
/// The suffix names the kind only. It never says whether the file is encrypted:
/// the passphrase can be turned on or off at any time, and renaming every file
/// on the server when it changes would be a mass operation against the backend.
/// The reader sniffs the magic bytes after decrypting.
enum AttachmentKind {
  image('.kmi'),
  audio('.kma');

  const AttachmentKind(this.suffix);

  /// The extension of this kind on the remote storage.
  final String suffix;
}

/// The remote file name of an attachment: `<attachmentId>` plus the suffix of
/// its [kind].
String attachmentRemoteName(
  String attachmentId, [
  AttachmentKind kind = AttachmentKind.image,
]) => '$attachmentId${kind.suffix}';

/// The attachment id carried by a remote file name, or null when [name] is not
/// an attachment of a known kind.
String? attachmentIdFromRemoteName(String name) {
  for (final kind in AttachmentKind.values) {
    if (!name.endsWith(kind.suffix)) continue;
    final id = name.substring(0, name.length - kind.suffix.length);
    return id.isEmpty ? null : id;
  }
  return null;
}
