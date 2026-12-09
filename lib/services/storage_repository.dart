// lib/services/storage_repository.dart

import '../database/database.dart';
import 'tag_config.dart';

/// SharedPreferences key holding the active sync backend ("kdrive" or
/// "webdav"). Read by main() to pick the storage injected into MemoProvider.
const String kSyncBackendKey = 'sync_backend';

/// Backend names accepted by [kSyncBackendKey].
const String kSyncBackendKDrive = 'kdrive';
const String kSyncBackendWebDav = 'webdav';

/// HTTP failure returned by a remote backend.
///
/// The status code is kept so callers can tell a transient failure from one
/// that cannot succeed on a retry: a 403/405 means the credentials or the
/// destination folder are wrong, and repeating the request three times only
/// makes a misconfigured sync look slow (it was retrying every note).
class RemoteHttpException implements Exception {
  final int statusCode;
  final String body;

  RemoteHttpException(this.statusCode, this.body);

  /// Timeout, rate limit and server errors are worth another attempt.
  bool get isRetryable =>
      statusCode == 408 || statusCode == 429 || statusCode >= 500;

  @override
  String toString() => 'HTTP $statusCode: $body';
}

/// No response arrived within the configured time.
///
/// A closed port on the local network does not answer at all, so a request
/// without a limit waits for the operating system timeout (minutes) and the
/// app looks frozen.
class RemoteTimeoutException implements Exception {
  const RemoteTimeoutException(this.timeout);

  final Duration timeout;

  @override
  String toString() => 'No response within ${timeout.inSeconds} seconds';
}

/// Result of the remote config file listing.
class RemoteConfigInfo {
  final String remoteFileId;
  final DateTime updatedAt;

  RemoteConfigInfo({required this.remoteFileId, required this.updatedAt});
}

/// Result of remote note listing.
class RemoteMemoInfo {
  final String remoteFileId;
  final String name;
  final DateTime updatedAt;

  RemoteMemoInfo({
    required this.remoteFileId,
    required this.name,
    required this.updatedAt,
  });
}

/// An image file stored next to the notes.
class RemoteAttachmentInfo {
  /// Backend id of the file: a path on WebDAV, a file id on kDrive.
  final String remoteFileId;

  /// File name, `<attachmentId>` plus the suffix of its kind (`<id>.kmi`).
  final String name;

  RemoteAttachmentInfo({required this.remoteFileId, required this.name});
}

/// Complete note downloaded from remote storage.
class RemoteMemo {
  final Memo memo;
  final List<Block> blocks;

  /// Tag uuids carried by the note. The names and colours live in the shared
  /// config (`.kmcfg`), not in the note.
  final List<String> tags;

  /// Whether the remote file was encrypted when it was read.
  ///
  /// The sync compares this with the backend's current setting, so a
  /// downloaded note is only re-uploaded when the two differ (for example
  /// after encryption was enabled).
  final bool wasEncrypted;

  /// Whether this file is the tombstone of a permanently deleted note.
  ///
  /// A tombstone carries no content: it only says the note must be deleted on
  /// every device, so nobody re-uploads the version it still holds.
  final bool tombstone;

  /// When the note was permanently deleted, for a tombstone payload.
  final DateTime? deletedAt;

  /// Version of the payload format the file was written with.
  ///
  /// 0 means a client that predates the marker (0.3.3 and older). A value above
  /// [remotePayloadSchema] means a newer kMemo wrote it: this build reads the
  /// note and keeps its unknown fields, but it never publishes over it.
  final int schema;

  RemoteMemo({
    required this.memo,
    required this.blocks,
    this.tags = const [],
    this.wasEncrypted = false,
    this.tombstone = false,
    this.deletedAt,
    this.schema = 0,
  });
}

/// Abstraction of remote note storage.
///
/// kMemo remains offline-first: the local SQLite is the source of truth.
/// The remote storage is used only for backup and sync, and may be unavailable.
/// This layer only mirrors changes to the remote destination (kDrive,
/// WebDAV, etc.) asynchronously, without blocking the UI.
abstract class StorageRepository {
  /// Initialize the repository (load saved configuration, etc.).
  Future<void> init();

  /// Indicate if the repository is configured and ready for sync.
  bool get isConfigured;

  /// Removes the stored configuration and every secret of this backend, so it
  /// can be configured again from scratch (the symmetric pair of configure()).
  Future<void> clearConfiguration();

  /// Human-readable name of the storage type (e.g. "kDrive", "WebDAV").
  String get storageName;

  /// Stable identifier of the backend, one of the [kSyncBackendKey] values.
  ///
  /// The UI uses it to pick the right label; never match on [storageName],
  /// which is display text and may be translated.
  String get backendId;

  /// When the last successful sync ended, for the UI. A backend that does not
  /// report it leaves it null.
  DateTime? get lastSync => null;

  /// Whether the notes must be encrypted before leaving the device.
  ///
  /// When this is true and [EncryptionService] has no passphrase loaded, the
  /// caller aborts the sync and every upload throws instead of writing a note
  /// in plain text.
  bool get encryptionEnabled => false;

  /// Passphrase stored by the backend, used to retry a note that failed to
  /// decrypt with the passphrase loaded at startup.
  Future<String?> getEncryptionPassphrase() async => null;

  /// Publishes the tombstone of a permanently deleted note.
  ///
  /// Unlike [deleteMemo], which removes the file and is invisible to every
  /// other device, this writes a tombstone payload under the note's file name,
  /// so the deletion reaches the devices that still hold the note. Returns the
  /// remote id of the written file, or null when the backend is not configured.
  Future<String?> uploadTombstone(
    String uuid,
    DateTime deletedAt, {
    String? remoteFileId,
  }) {
    // A backend that does not implement this cannot publish a deletion, and
    // reporting success would mark the tombstone as sent while the note stays
    // in the folder. Fail so the sync logs it and retries next cycle.
    throw UnimplementedError(
      '$storageName cannot publish tombstones; the note would come back on the '
      'next sync of another device',
    );
  }

  /// Turns encryption on for this backend with [passphrase], without going
  /// through `configure()` (which needs the whole form).
  ///
  /// Used when the remote folder is found to hold encrypted notes while this
  /// device was configured without encryption: the passphrase the user typed to
  /// read them is the backend's, so the only consistent state is encryption on.
  /// The alternative — rewriting those files with the encryption off — would
  /// publish every note in plain text.
  ///
  /// Returns false when the passphrase could not be persisted (keychain
  /// unavailable); encryption is still on for this session.
  Future<bool> adoptEncryption(String passphrase) async => false;

  /// Whether the backend keeps a version history that can be cleared.
  /// kDrive versions every upload; WebDAV simply overwrites the file.
  bool get supportsVersionHistory => false;

  /// Guards used by the caller (MemoProvider) to throttle sync frequency.
  bool get syncAllowed => true;

  /// Marks the completed sync cycle (used for rate-limit throttling).
  void markSyncedNow() {}

  /// Uploads a note to remote storage and returns the remote id
  /// created (or null if unavailable).
  Future<String?> uploadMemo(
    Memo memo,
    List<Block> blocks, {
    List<String> tags = const [],
  });

  /// Uploads an arbitrary file (for example the .docx built by the export
  /// action) to the same remote folder the notes use.
  ///
  /// This does not go through the note payload, so the file is **not**
  /// encrypted even when [encryptionEnabled] is true: it is a user-requested
  /// export of the note content. Callers that can upload sensitive data
  /// should tell the user about it.
  ///
  /// Returns the remote id when the backend reports one.
  Future<String?> uploadFile({
    required String fileName,
    required List<int> bytes,
  });

  /// The shared config file in the notes folder, or null when it does not
  /// exist yet.
  Future<RemoteConfigInfo?> getRemoteConfig() async => null;

  /// Downloads the shared config file.
  Future<List<int>?> downloadConfig(RemoteConfigInfo info) async => null;

  /// Writes the shared config file. The bytes are already encoded (and
  /// encrypted when the backend encrypts), so this is a plain file upload.
  Future<String?> uploadConfig(List<int> bytes) =>
      uploadFile(fileName: kTagConfigFileName, bytes: bytes);

  /// Removes a note from remote storage.
  Future<void> deleteMemo(String remoteFileId);

  /// Lists the notes available in remote storage.
  Future<List<RemoteMemoInfo>> listRemoteMemos();

  /// Downloads a complete note from remote storage.
  /// Returns null if the note cannot be decrypted (wrong passphrase or corrupted data).
  Future<RemoteMemo?> downloadMemo(String remoteFileId);

  // ---------------------------------------------------------------------
  // Attachments (image files)
  // ---------------------------------------------------------------------

  /// Whether the backend stores attachment files next to the notes.
  ///
  /// The files live in an `attachments` folder inside the notes folder, so a
  /// backend that can write a note can write an image too.
  bool get supportsAttachments => true;

  /// Uploads (or overwrites) the attachment [attachmentId] with [bytes].
  ///
  /// [bytes] are already encoded by the caller (encrypted when the backend
  /// requires it). Returns the remote id the backend reports, or null when it
  /// reports none. Throws when the write failed, so the caller keeps the file
  /// queued for the next cycle.
  Future<String?> uploadAttachment(String attachmentId, List<int> bytes) async {
    throw UnimplementedError('$storageName cannot store attachments');
  }

  /// Downloads the attachment [attachmentId].
  ///
  /// Throws [RemoteHttpException] with status 404 when the file is not on the
  /// server, so the caller can tell a missing file from a network failure.
  Future<List<int>> downloadAttachment(String attachmentId) async {
    throw UnimplementedError('$storageName cannot store attachments');
  }

  /// Lists the attachment files in the remote folder.
  Future<List<RemoteAttachmentInfo>> listRemoteAttachments() async => const [];

  /// Removes an attachment file.
  ///
  /// [remoteFileId] is what [uploadAttachment] or [listRemoteAttachments]
  /// returned for this backend. A file that is already gone is not an error.
  Future<void> deleteAttachment(String remoteFileId) async {}
}
