// lib/providers/memo_provider.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';
import '../database/database.dart';
import '../models/attachment_paths.dart';
import '../models/home_sort.dart';
import '../models/tags.dart';
import '../services/backup_service.dart';
import '../services/image_attachment_service.dart';
import '../services/memo_serialization.dart';
import '../services/tag_config.dart';
import '../services/storage_repository.dart';
import '../services/sync_merge.dart';
import '../services/encryption_service.dart';
import '../services/widget_service.dart';
import '../services/sync_debug_log.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_provider.dart'
    show
        kImageOrphanRetentionDaysKey,
        kTrashRetentionDaysKey,
        kTrashRetentionDefaultDays;

class MemoProvider extends ChangeNotifier {
  final AppDatabase _db;
  StorageRepository? _storage;
  List<Memo> _memos = [];
  bool _isLoading = true;
  final _uuid = const Uuid();
  Timer? _syncDebounce;
  Timer? _widgetDebounce;
  final Duration _syncDebounceDelay;

  /// Cycle in progress, if any. Concurrent calls join it instead of planning
  /// a second time from the same state (see [performSync]).
  Future<int>? _activeSync;

  /// A local change arrived while a cycle was running. The automatic cycle in
  /// progress may have planned before it, so another debounced cycle follows.
  bool _localChangesDuringSync = false;

  /// Set when the last attempt was refused because encryption is on but the
  /// passphrase is not loaded. The automatic sync swallows the error, so
  /// without this the notes would stay local with no visible sign.
  bool _syncBlockedNoPassphrase = false;
  bool get syncBlockedNoPassphrase => _syncBlockedNoPassphrase;

  /// Logs to the console in debug builds and to `sync.log` in every build.
  void _syncLog(String message) {
    debugPrint(message);
    SyncDebugLog.log(message);
  }

  /// Editing a note writes to the database on every keystroke, and each write
  /// used to rebuild the whole widget payload. The widget is only visible when
  /// the app is in the background, so the rebuild waits for a short pause
  /// instead of running once per keystroke.
  static const Duration _widgetDebounceDelay = Duration(milliseconds: 300);

  // Preview cache: blocks grouped by memo uuid, warmed on every memo-list
  // change so cards can render synchronously instead of querying SQLite on
  // each build (which caused jank and height jumps while scrolling).
  final Map<String, List<Block>> _blocksByMemo = {};

  // Tag cache: the tags of every note, refreshed with the block cache so a
  // card build or the home filter never queries SQLite while scrolling.
  final Map<String, List<Tag>> _tagsByMemo = {};

  /// Tag currently filtering the home. Null means every active note.
  ///
  /// This is a view, not a saved setting: a restart clears it. The notes keep
  /// their tags; only the list on the home is narrowed.
  Tag? _activeTag;

  /// Number of active notes that carry each tag, used by the filter badges.
  /// Archived and trashed notes are left out, so the number matches the list
  /// the filter produces.
  final Map<String, int> _tagNoteCounts = {};

  /// A local tag name or colour changed, so the shared config has to be
  /// written on the next cycle. The notes themselves do not change.
  bool _tagConfigDirty = false;
  static const _tagConfigRevisionKey = 'tag_config_revision';

  // Home ordering preferences (persisted in SharedPreferences).
  HomeSortMode _sortMode = HomeSortMode.updated;
  bool _sortAscending = false;

  /// Number of notes uploaded or downloaded during the last sync.
  ///
  /// A note deleted because another device published its tombstone is not
  /// counted here: it is not a note that arrived, it is one that left, and the
  /// report says so with [lastSyncDeletedCount].
  int lastSyncNoteCount = 0;

  /// Number of local notes deleted during the last sync because another device
  /// published their tombstone.
  int lastSyncDeletedCount = 0;

  /// Remote notes the last sync could not read (missing passphrase, wrong
  /// passphrase or a corrupted file).
  ///
  /// A background sync cannot ask for the passphrase, so without this the note
  /// would stay out of sync without the user ever knowing. The home screen
  /// shows a warning while this is greater than zero.
  int _undecryptableNotes = 0;
  int get undecryptableNotes => _undecryptableNotes;

  /// Notes whose remote copy exists but was never read by this device (a
  /// backend or folder switch, or a database restored from a backup).
  ///
  /// Overwriting them with the local version is destructive, so the sync waits
  /// for the user to confirm instead of doing it silently.
  int _overwritePending = 0;
  int get overwritePending => _overwritePending;

  /// Notes this device downloaded from a newer kMemo.
  ///
  /// They carry fields or block types this build does not know, so it never
  /// publishes over them: the remote copy stays as the newer version wrote it,
  /// and an edit made here waits for the app to be updated. The home screen
  /// shows a warning while this is greater than zero.
  int get newerPayloadNotes => _memos
      .where((m) => !m.isDeleted && (m.remoteSchema ?? 0) > remotePayloadSchema)
      .length;

  /// Phase of the cycle that is running, so the progress card can name it.
  SyncPhase _syncPhase = SyncPhase.idle;
  SyncPhase get syncPhase => _syncPhase;

  /// Whether a sync cycle is running, manual or automatic.
  bool get isSyncing => _activeSync != null;

  /// [attachmentServiceFactory] builds the service that reads and writes the
  /// image files. Production never passes it; the tests use it to give each
  /// simulated device its own folder.
  ///
  /// [appVersion] is the `version+build` label recorded in every `sync start`
  /// line. The log persists across app updates, so the version is read once at
  /// startup and stored here instead of loading asynchronously during a cycle.
  MemoProvider(
    this._db, {
    StorageRepository? storage,
    ImageAttachmentService Function()? attachmentServiceFactory,
    this.appVersion = 'unknown',
    Duration syncDebounceDelay = const Duration(seconds: 3),
  }) : _storage = storage,
       _syncDebounceDelay = syncDebounceDelay,
       _attachmentServiceFactory =
           attachmentServiceFactory ?? (() => ImageAttachmentService()) {
    _loadSortPreferences();
    _listenToMemos();
  }

  /// Version and build number that produced the sync log entries.
  final String appVersion;

  final ImageAttachmentService Function() _attachmentServiceFactory;

  /// Whether the attachment rows were created from the notes already stored.
  bool _attachmentsAdopted = false;

  /// Creates the attachment rows for the images the notes already reference.
  ///
  /// Runs once per app run, at the start of the first cycle: an image imported
  /// before the rows existed (or after a database restore) is uploaded once and
  /// becomes visible to the reference sweep, instead of looking like an orphan
  /// or never reaching the other device. It is deliberately not started from
  /// the constructor, where the unawaited database work would outlive the
  /// caller and delay the first queries of the editor.
  Future<void> _adoptStoredAttachments() async {
    if (_attachmentsAdopted) return;
    try {
      await _db.backfillAttachmentRows();
      _attachmentsAdopted = true;
    } catch (e) {
      _syncLog('[MemoProvider] attachment backfill failed: $e');
    }
  }

  @override
  void dispose() {
    _syncDebounce?.cancel();
    _widgetDebounce?.cancel();
    super.dispose();
  }

  List<Memo> get memos => _memos;

  /// Backend used by the next sync (kDrive or WebDAV).
  StorageRepository? get storage => _storage;

  /// Switches the sync backend at runtime, after the user configures it.
  void useStorage(StorageRepository? storage) {
    _storage = storage;
    debugPrint(
      '[MemoProvider] useStorage(): ${storage?.storageName ?? 'none'} '
      '(configured=${storage?.isConfigured})',
    );
  }

  HomeSortMode get sortMode => _sortMode;
  bool get sortAscending => _sortAscending;

  List<Memo> get activeMemos => _sortedActive(_memos);
  List<Memo> get archivedMemos =>
      _memos.where((m) => m.isArchived && !m.isDeleted).toList();
  List<Memo> get deletedMemos => _memos.where((m) => m.isDeleted).toList();

  /// The tag filtering the home, or null when every active note is shown.
  Tag? get activeTag => _activeTag;
  String? get activeTagId => _activeTag?.id;

  /// Active notes that carry each tag. Archived and trashed notes are not
  /// counted: the badge must match the list the filter shows.
  Map<String, int> get tagNoteCounts => _tagNoteCounts;

  /// Narrows the home to [tag], or clears the filter when it is null.
  void setActiveTag(Tag? tag) {
    if (_activeTag == tag) return;
    _activeTag = tag;
    notifyListeners();
  }

  /// Active notes in the home order, narrowed by [activeTag] when set.
  List<Memo> get homeMemos {
    final sorted = _sortedActive(_memos);
    final id = _activeTag?.id;
    if (id == null) return sorted;
    return sorted
        .where((m) => _tagsByMemo[m.uuid]?.any((t) => t.id == id) ?? false)
        .toList(growable: false);
  }

  bool get isLoading => _isLoading;

  List<Memo> _sortedActive(List<Memo> source) {
    final list = source
        .where((m) => !m.isArchived && !m.isDeleted)
        .toList(growable: false);
    final sorted = List<Memo>.from(list);
    sorted.sort((a, b) => compareMemosForSort(a, b, _sortMode, _sortAscending));
    return sorted;
  }

  Future<void> _loadSortPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _sortMode = homeSortModeFromName(prefs.getString(kHomeSortModeKey));
      _sortAscending = prefs.getBool(kHomeSortAscendingKey) ?? false;
      notifyListeners();
      _updateWidgetData();
    } catch (_) {
      // Keep the defaults if preferences cannot be read.
    }
  }

  /// Changes the home sort mode and persists it. Switching to
  /// [HomeSortMode.custom] for the first time seeds [Memo.sortIndex] from the
  /// order currently on screen, so nothing jumps around.
  Future<void> setSortMode(HomeSortMode mode) async {
    if (mode == _sortMode) return;
    if (mode == HomeSortMode.custom) {
      await _ensureCustomOrderInitialized();
    }
    _sortMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kHomeSortModeKey, mode.name);
    _updateWidgetData();
  }

  Future<void> setSortAscending(bool value) async {
    if (value == _sortAscending) return;
    _sortAscending = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kHomeSortAscendingKey, value);
    _updateWidgetData();
  }

  /// Seeds the manual order from the current display order, once.
  Future<void> _ensureCustomOrderInitialized() async {
    final prefs = await SharedPreferences.getInstance();
    final initialized = prefs.getBool(kHomeCustomOrderInitializedKey) ?? false;
    if (initialized) return;

    // Order the notes the way they are displayed right now (previous mode).
    final ordered = _sortedActive(_memos).map((m) => m.uuid).toList();
    _applySortIndexes(ordered);
    await _writeSortIndexes(ordered);
    await prefs.setBool(kHomeCustomOrderInitializedKey, true);
  }

  /// Persists the manual order. [orderedUuids] must contain the full active
  /// list in its new display order (pinned notes first).
  Future<void> reorderActiveMemos(List<String> orderedUuids) async {
    // Optimistic in-memory update so the list does not snap back on drop.
    _applySortIndexes(orderedUuids);
    await _writeSortIndexes(orderedUuids);
  }

  void _applySortIndexes(List<String> orderedUuids) {
    final indexByUuid = <String, int>{};
    for (var i = 0; i < orderedUuids.length; i++) {
      indexByUuid[orderedUuids[i]] = i;
    }
    _memos = _memos
        .map(
          (m) => indexByUuid.containsKey(m.uuid)
              ? m.copyWith(sortIndex: indexByUuid[m.uuid])
              : m,
        )
        .toList();
    notifyListeners();
  }

  Future<void> _writeSortIndexes(List<String> orderedUuids) async {
    await _db.transaction(() async {
      for (var i = 0; i < orderedUuids.length; i++) {
        await (_db.update(_db.memos)
              ..where((t) => t.uuid.equals(orderedUuids[i])))
            .write(MemosCompanion(sortIndex: Value(i)));
      }
    });
  }

  /// Index that puts a new (or duplicated) note at the top of the non-pinned
  /// section.
  int nextTopSortIndex() {
    final active = _memos.where((m) => !m.isArchived && !m.isDeleted);
    final nonPinned = active.where((m) => !m.isPinned).toList();
    if (nonPinned.isNotEmpty) {
      var min = nonPinned.first.sortIndex;
      for (final memo in nonPinned) {
        if (memo.sortIndex < min) min = memo.sortIndex;
      }
      return min - 1;
    }
    final pinned = active.where((m) => m.isPinned).toList();
    if (pinned.isNotEmpty) {
      var max = pinned.first.sortIndex;
      for (final memo in pinned) {
        if (memo.sortIndex > max) max = memo.sortIndex;
      }
      return max + 1;
    }
    return 0;
  }

  /// Searches active notes by title and block content (case-insensitive).
  ///
  /// When [tagId] is set, the results are narrowed to the notes that carry
  /// that tag, so the home search respects the active tag filter.
  Future<List<Memo>> searchMemos(String query, {String? tagId}) async {
    final term = '%${query.toLowerCase()}%';
    final tagTerm = '%${tagKey(query)}%';
    final tagFilter = tagId == null
        ? ''
        : ' AND EXISTS (SELECT 1 FROM memo_tags WHERE '
              'memo_tags.memo_uuid = memos.uuid AND memo_tags.tag_id = ?3)';
    final rows = await _db
        .customSelect(
          'SELECT * FROM memos WHERE is_archived = 0 AND is_deleted = 0 AND '
          '(LOWER(title) LIKE ?1 OR EXISTS ('
          'SELECT 1 FROM blocks WHERE blocks.memo_uuid = memos.uuid '
          'AND blocks.is_deleted = 0 AND LOWER(content) LIKE ?1) OR EXISTS ('
          'SELECT 1 FROM memo_tags JOIN tags ON tags.id = memo_tags.tag_id '
          'WHERE memo_tags.memo_uuid = memos.uuid AND tags.deleted_at IS NULL '
          'AND (LOWER(tags.name) LIKE ?1 OR tags.key LIKE ?2)))'
          '$tagFilter',
          variables: [
            Variable.withString(term),
            Variable.withString(tagTerm),
            if (tagId != null) Variable.withString(tagId),
          ],
          readsFrom: {_db.memos, _db.blocks, _db.tags, _db.memoTags},
        )
        .get();
    final results = rows.map((row) => _db.memos.map(row.data)).toList();
    results.sort(
      (a, b) => compareMemosForSort(a, b, _sortMode, _sortAscending),
    );
    return results;
  }

  void _listenToMemos() {
    _db.watchAllMemos().listen(
      (listOfMemos) {
        _memos = listOfMemos;
        _isLoading = false;
        notifyListeners();
        _updateWidgetData();
        _refreshBlocksCache();
        _refreshTagsCache();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Rebuilds the block preview cache in a single query. Called whenever the
  /// memo list changes (add, edit, archive, delete, sync), never while the
  /// user is scrolling, so card builds stay synchronous.
  Future<void> _refreshBlocksCache() async {
    try {
      final blocks = await _db.getAllBlocks();
      final grouped = <String, List<Block>>{};
      for (final block in blocks) {
        grouped.putIfAbsent(block.memoUuid, () => []).add(block);
      }
      _blocksByMemo
        ..clear()
        ..addAll(grouped);
      notifyListeners();
    } catch (_) {
      // Keep the previous cache if the query fails.
    }
  }

  /// Blocks for [memoUuid] if already cached, or null when not loaded yet.
  List<Block>? cachedBlocksFor(String memoUuid) => _blocksByMemo[memoUuid];

  /// Rebuilds the tag cache in one query, next to the block cache.
  Future<void> _refreshTagsCache() async {
    try {
      final grouped = await _db.tagsByMemo();
      _tagsByMemo
        ..clear()
        ..addAll(grouped);
      _recomputeTagNoteCounts();
      notifyListeners();
    } catch (_) {
      // Keep the previous cache if the query fails.
    }
  }

  /// Rebuilds the per-tag counts from the memo and tag caches. No query: the
  /// caches already hold everything the badges need.
  void _recomputeTagNoteCounts() {
    _tagNoteCounts.clear();
    for (final memo in _memos) {
      if (memo.isArchived || memo.isDeleted) continue;
      for (final tag in _tagsByMemo[memo.uuid] ?? const <Tag>[]) {
        _tagNoteCounts[tag.id] = (_tagNoteCounts[tag.id] ?? 0) + 1;
      }
    }
  }

  /// The tags of [memoUuid], from the cache. Empty until the first load.
  List<Tag> tagsFor(String memoUuid) => _tagsByMemo[memoUuid] ?? const [];

  /// Reads the tags of one note from the database, for the editor.
  Future<List<Tag>> loadTagsFor(String memoUuid) => _db.tagsForMemo(memoUuid);

  // -------------------------------------------------------------------------
  // Tags
  // -------------------------------------------------------------------------

  Future<List<TagWithCount>> allTagsWithCounts() => _db.getAllTagsWithCounts();

  /// The tag with [name], creating it when the normalised key is new.
  ///
  /// A deleted tag with the same key is revived instead of leaving a second
  /// row: the unique key would reject it, and the tombstone has to keep one
  /// identity for the notes that still reference it.
  Future<Tag> createTag(String name, {int? color}) async {
    final display = name.trim();
    final key = tagKey(display);
    final existing = await _db.tagByKey(key);
    final now = DateTime.now().toUtc();
    if (existing != null) {
      if (existing.deletedAt == null) return existing;
      await _db.reviveTag(
        existing.id,
        name: display,
        key: key,
        color: color,
        clearColor: color == null,
        changedAt: now,
      );
      await _refreshTagsCache();
      _tagConfigDirty = true;
      _scheduleSync();
      return (await _db.tagById(existing.id))!;
    }
    final id = _uuid.v4();
    await _db.insertTag(
      id: id,
      name: display,
      key: key,
      createdAt: now,
      changedAt: now,
      color: color,
    );
    await _refreshTagsCache();
    _tagConfigDirty = true;
    _scheduleSync();
    return (await _db.tagById(id))!;
  }

  /// Renames or recolours a tag.
  ///
  /// The name and the colour are metadata in the shared config; the notes
  /// carry only the uuid, so nothing is marked for sync here. A rename that
  /// collides with another tag is refused.
  Future<void> updateTag(
    String id, {
    String? name,
    int? color,
    bool clearColor = false,
  }) async {
    final display = name?.trim();
    String? key;
    if (display != null) {
      key = tagKey(display);
      final existing = await _db.tagByKey(key);
      if (existing != null && existing.id != id) {
        throw StateError('tag key already exists');
      }
    }
    final current = await _db.tagById(id);
    final now = DateTime.now().toUtc();
    final changedAt = current != null && !now.isAfter(current.changedAt)
        ? current.changedAt.add(const Duration(seconds: 1))
        : now;
    await _db.updateTag(
      id,
      name: display,
      key: key,
      color: color,
      clearColor: clearColor,
      changedAt: changedAt,
    );
    if (_activeTag?.id == id) {
      _activeTag = await _db.tagById(id);
    }
    await _refreshTagsCache();
    _tagConfigDirty = true;
    _scheduleSync();
  }

  /// Deletes a tag. The row stays as a tombstone for the shared config; the
  /// links go, so the next save of a note drops the id from its payload.
  Future<void> deleteTag(String id) async {
    await _db.markTagDeleted(id, DateTime.now().toUtc());
    if (_activeTag?.id == id) _activeTag = null;
    await _refreshTagsCache();
    _tagConfigDirty = true;
    _scheduleSync();
  }

  Future<void> setMemoTags(String memoUuid, Iterable<String> tagIds) async {
    await _db.setMemoTags(memoUuid, tagIds);
    await _db.updateMemoState(memoUuid, const MemosCompanion());
    await _refreshTagsCache();
    _scheduleSync();
  }

  /// Applies the tag ids of a downloaded payload. The names and colours come
  /// from the shared config, not from the note.
  Future<void> applyRemoteTags(String memoUuid, List<String> tagIds) async {
    final ids = tagIds.where((id) => id.isNotEmpty).toSet();
    await _db.setMemoTags(memoUuid, ids);
    await _refreshTagsCache();
  }

  /// Reads and writes `config.kmcfg`, the shared tag list.
  ///
  /// A device with no config and local tags creates it. A device that meets an
  /// existing config merges by id and, for a tag with the same normalised name
  /// but another id, adopts the remote id: the links move and the notes with
  /// those links are marked for sync, because their payload carries the id.
  Future<void> _syncTagConfig(
    StorageRepository storage, {
    Future<String?> Function(String)? requestPassphrase,
  }) async {
    if (!storage.isConfigured) return;
    final prefs = await SharedPreferences.getInstance();
    try {
      final info = await storage.getRemoteConfig();
      final localTags = await _db.allTags();
      if (info == null) {
        if (localTags.isEmpty) return;
        await storage.uploadConfig(
          encodeTagConfig(
            localTags,
            encryptionRequired: storage.encryptionEnabled,
          ),
        );
        final after = await storage.getRemoteConfig();
        if (after != null) {
          await prefs.setInt(
            _tagConfigRevisionKey,
            after.updatedAt.millisecondsSinceEpoch,
          );
        }
        _tagConfigDirty = false;
        _syncLog(
          '[MemoProvider] tag config created (${localTags.length} tags)',
        );
        return;
      }
      final revision = info.updatedAt.millisecondsSinceEpoch;
      final stored = prefs.getInt(_tagConfigRevisionKey);
      if (!_tagConfigDirty && stored == revision) return;
      final bytes = await storage.downloadConfig(info);
      if (bytes == null) return;
      var config = decodeTagConfig(bytes);
      if (config == null && tagConfigRequiresPassphrase(bytes)) {
        // The header says the tags are encrypted. Ask for the passphrase now,
        // before the notes, so a new device does not need a note first.
        if (requestPassphrase != null &&
            !EncryptionService.instance.isEnabled) {
          final pass = await requestPassphrase(kTagConfigFileName);
          if (pass != null && pass.trim().isNotEmpty) {
            // Try the passphrase on the config before adopting it for the
            // backend: a wrong one would be stored and every later upload
            // would be blocked by the encryption guard.
            EncryptionService.instance.enable(pass);
            config = decodeTagConfig(bytes);
            if (config == null) {
              EncryptionService.instance.disable();
              _syncLog('[MemoProvider] tag config passphrase rejected');
            } else {
              await _adoptRemoteEncryption(storage, pass);
            }
          }
        }
        if (config == null) {
          _syncLog('[MemoProvider] tag config needs the passphrase');
          return;
        }
      }
      if (config == null) {
        _syncLog('[MemoProvider] tag config unreadable');
        return;
      }
      final changed = await mergeTagConfig(config.tags);
      final merged = await _db.allTags();
      if (changed || _tagConfigDirty) {
        await storage.uploadConfig(
          encodeTagConfig(
            merged,
            encryptionRequired: storage.encryptionEnabled,
          ),
        );
        final after = await storage.getRemoteConfig();
        if (after != null) {
          await prefs.setInt(
            _tagConfigRevisionKey,
            after.updatedAt.millisecondsSinceEpoch,
          );
        }
        _tagConfigDirty = false;
        _syncLog('[MemoProvider] tag config merged and published');
      } else {
        await prefs.setInt(_tagConfigRevisionKey, revision);
      }
    } catch (e) {
      _syncLog('[MemoProvider] tag config error: $e');
    }
  }

  /// A [Tag] carrying the fields of a config entry, for the active filter.
  Tag _tagFromConfig(TagConfigEntry entry) => Tag(
    id: entry.id,
    name: entry.name,
    key: entry.key,
    color: entry.color,
    createdAt: entry.createdAt,
    changedAt: entry.changedAt,
    deletedAt: entry.deletedAt,
  );

  /// Merges the remote tags into the local table. Returns whether anything
  /// changed and therefore needs to be published.
  ///
  /// Public so the adoption test can drive it without a backend; the sync is
  /// the only production caller.
  Future<bool> mergeTagConfig(List<TagConfigEntry> remote) async {
    var changed = false;
    final local = await _db.allTags();
    final byId = {for (final tag in local) tag.id: tag};
    final byKey = {for (final tag in local) tag.key: tag};

    for (final entry in remote) {
      final current = byId[entry.id];
      if (current != null) {
        if (!entry.changedAt.isAfter(current.changedAt)) continue;
        if (entry.id == _activeTag?.id) {
          _activeTag = entry.deletedAt != null ? null : _tagFromConfig(entry);
        }
        if (entry.deletedAt != null) {
          await _db.markTagDeleted(entry.id, entry.deletedAt!);
        } else if (current.deletedAt != null) {
          await _db.reviveTag(
            entry.id,
            name: entry.name,
            key: entry.key,
            changedAt: entry.changedAt,
            color: entry.color,
          );
        } else {
          await _db.updateTag(
            entry.id,
            name: entry.name,
            key: entry.key,
            color: entry.color,
            changedAt: entry.changedAt,
          );
        }
        changed = true;
        continue;
      }

      final sameName = byKey[entry.key];
      if (sameName != null) {
        // The other device created the same tag first. The remote id wins:
        // move the links, drop the local row and mark the notes that carried
        // it, because their payload has to write the new id.
        if (_activeTag?.id == sameName.id) {
          _activeTag = entry.deletedAt != null ? null : _tagFromConfig(entry);
        }
        final memoUuids = await _db.remapTagLinks(sameName.id, entry.id);
        await _db.hardDeleteTag(sameName.id);
        await _db.insertTag(
          id: entry.id,
          name: entry.name,
          key: entry.key,
          createdAt: entry.createdAt,
          changedAt: entry.changedAt,
          color: entry.color,
          deletedAt: entry.deletedAt,
        );
        for (final uuid in memoUuids) {
          await _db.updateMemoState(uuid, const MemosCompanion());
        }
        byKey.remove(sameName.key);
        changed = true;
      } else {
        await _db.insertTag(
          id: entry.id,
          name: entry.name,
          key: entry.key,
          createdAt: entry.createdAt,
          changedAt: entry.changedAt,
          color: entry.color,
          deletedAt: entry.deletedAt,
        );
        changed = true;
      }
    }
    await _refreshTagsCache();
    return changed;
  }

  Future<Memo> createNewMemo() async {
    final now = DateTime.now().toUtc();
    final memo = Memo(
      uuid: _uuid.v4(),
      title: '',
      createdAt: now,
      updatedAt: now,
      isSynced: false,
      colorIndex: 0,
      bgImageIndex: -1,
      imageAttachments: '[]',
      audioAttachments: '[]',
      linkAttachments: '[]',
      isArchived: false,
      isDeleted: false,
      isPinned: false,
      sortIndex: nextTopSortIndex(),
    );

    await _db.transaction(() async {
      await _db.into(_db.memos).insert(memo, mode: InsertMode.insertOrReplace);

      await _db
          .into(_db.blocks)
          .insert(
            BlocksCompanion.insert(
              uuid: _uuid.v4(),
              memoUuid: memo.uuid,
              type: BlockType.text,
              content: const Value({'text': ''}),
              sortOrder: const Value(0),
              isDeleted: const Value(false),
            ),
          );
    });

    return memo;
  }

  /// Creates a note from images shared by another app.
  ///
  /// [sourcePaths] are the private copies the Android activity made from the
  /// shared content URIs, and [caption] is the optional text that came with
  /// them. Every image goes through [ImageAttachmentService.import], so it is
  /// validated and re-encoded like a picked one; a file that cannot be read is
  /// left out. Returns null when nothing could be attached and there is no
  /// caption, so the caller does not create an empty note.
  Future<Memo?> createNoteFromSharedImages({
    required List<String> sourcePaths,
    required int maxSide,
    required bool resize,
    String caption = '',
  }) async {
    if (sourcePaths.isEmpty && caption.isEmpty) return null;
    final now = DateTime.now().toUtc();
    final memo = Memo(
      uuid: _uuid.v4(),
      title: '',
      createdAt: now,
      updatedAt: now,
      isSynced: false,
      colorIndex: 0,
      bgImageIndex: -1,
      imageAttachments: '[]',
      audioAttachments: '[]',
      linkAttachments: '[]',
      isArchived: false,
      isDeleted: false,
      isPinned: false,
      sortIndex: nextTopSortIndex(),
    );

    final service = _attachmentServiceFactory();
    final attachments = <String>[];
    for (final path in sourcePaths) {
      try {
        final imported = await service.import(
          sourcePath: path,
          memoUuid: memo.uuid,
          maxSide: maxSide,
          resize: resize,
        );
        attachments.add(imported.relativePath);
      } catch (_) {
        // Not a JPEG/PNG, too large or unreadable: leave it out.
      }
    }
    if (attachments.isEmpty && caption.isEmpty) return null;

    final note = memo.copyWith(imageAttachments: jsonEncode(attachments));
    final blocks = <Block>[];
    if (caption.isNotEmpty) {
      blocks.add(
        Block(
          id: 0,
          uuid: _uuid.v4(),
          memoUuid: note.uuid,
          type: BlockType.text,
          content: {'text': caption},
          sortOrder: 0,
          isDeleted: false,
        ),
      );
    }
    await saveMemo(note, blocks);
    return note;
  }

  Future<List<Block>> loadBlocks(String memoUuid) async {
    final cached = _blocksByMemo[memoUuid];
    if (cached != null) return cached;
    final blocks = await _db.getBlocksForMemo(memoUuid);
    _blocksByMemo[memoUuid] = blocks;
    return blocks;
  }

  Future<List<Block>> saveMemo(Memo memo, List<Block> blocks) async {
    // Local changes mark the note as not synced (needs upload). The remote
    // bookkeeping is deliberately not written here: `saveMemoWithBlocks` keeps
    // the stored values, so an edit can never roll back what a sync cycle
    // recorded while the editor was open (that produced conflict copies of our
    // own uploads).
    final List<Block> updatedBlocksList = List.from(blocks);

    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.memos,
      )..where((t) => t.uuid.equals(memo.uuid))).getSingleOrNull();
      final updatedMemo = memo.copyWith(
        updatedAt: nextMemoTimestamp(
          existing?.updatedAt,
          DateTime.now().toUtc(),
        ),
        isSynced: false,
      );

      await _db.saveMemoRow(updatedMemo);

      final existingBlocks = await (_db.select(
        _db.blocks,
      )..where((t) => t.memoUuid.equals(memo.uuid))).get();

      final activeUuids = blocks.map((b) => b.uuid).toSet();

      final blocksToDelete = existingBlocks
          .where((b) => !activeUuids.contains(b.uuid))
          .toList();

      if (blocksToDelete.isNotEmpty) {
        final idsToDelete = blocksToDelete.map((b) => b.uuid).toList();
        await (_db.delete(_db.blocks)..where(
              (t) => t.memoUuid.equals(memo.uuid) & t.uuid.isIn(idsToDelete),
            ))
            .go();
      }

      // An image added to the note gets its sync row here, so the cycle the edit
      // schedules uploads it. The startup backfill runs once per app run, so
      // without this an image added afterwards stayed unknown to the upload pass
      // and waited for a restart (the file looked pending forever).
      for (final path in attachmentPathsFromJson(
        updatedMemo.imageAttachments,
      )) {
        final attachmentId = attachmentIdFromPath(path);
        if (attachmentId.isEmpty) continue;
        await _db.insertAttachmentRowIfMissing(
          attachmentId: attachmentId,
          memoUuid: memo.uuid,
          relativePath: path,
        );
      }

      for (int i = 0; i < updatedBlocksList.length; i++) {
        final block = updatedBlocksList[i];
        if (block.id == 0) {
          final generatedId = await _db
              .into(_db.blocks)
              .insert(
                BlocksCompanion.insert(
                  uuid: block.uuid,
                  memoUuid: block.memoUuid,
                  type: block.type,
                  content: Value(block.content),
                  sortOrder: Value(block.sortOrder),
                  isDeleted: Value(block.isDeleted),
                ),
                mode: InsertMode.insertOrReplace,
              );
          updatedBlocksList[i] = block.copyWith(id: generatedId);
        } else {
          await _db
              .into(_db.blocks)
              .insert(block, mode: InsertMode.insertOrReplace);
        }
      }
    });

    _scheduleSync();
    return updatedBlocksList;
  }

  /// Schedules a widget rebuild 300 ms after the last change (coalesced).
  void _updateWidgetData() {
    _widgetDebounce?.cancel();
    _widgetDebounce = Timer(_widgetDebounceDelay, () {
      _widgetDebounce = null;
      _writeWidgetData();
    });
  }

  /// Rebuilds the widget payload immediately: used when the app is resumed and
  /// when editor/theme options change, where the delay would be visible.
  Future<void> refreshWidget() async {
    _widgetDebounce?.cancel();
    _widgetDebounce = null;
    await _writeWidgetData();
  }

  Future<void> _writeWidgetData() async {
    // Determine whether the dark theme is active
    bool isDark = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIndex = prefs.getInt('theme_mode') ?? 0;
      if (themeIndex == 1) {
        isDark = false; // light
      } else if (themeIndex == 2) {
        isDark = true; // dark
      } else {
        // system - use the platform brightness
        isDark =
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark;
      }
    } catch (_) {
      isDark =
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    }
    await WidgetService.updateWidgetData(db: _db, isDark: isDark);
  }

  /// Schedules remote sync with debounce (avoids calling the API on every keystroke).
  void _scheduleSync() {
    final storage = _storage;
    if (storage == null || !storage.isConfigured) return;
    if (_activeSync != null) _localChangesDuringSync = true;
    _syncDebounce?.cancel();
    _syncDebounce = Timer(_syncDebounceDelay, () async {
      try {
        await performSync();
      } catch (_) {
        // Sync failures do not block the UI
      }
    });
  }

  /// Performs full sync: push (upload of unsynced local notes)
  /// and pull (download of remote notes not present locally).
  /// Returns the number of files that failed to decrypt (0 if none).
  /// If [force] is true, ignores the rate-limit guard.
  /// [requestPassphrase] is called when a remote note cannot be
  /// decrypted; should return the passphrase to try or null to ignore.
  /// [confirmDeleteRemote] is called after two failures; returns true to
  /// delete the remote file.
  ///
  /// A call that arrives while a cycle is running joins it instead of starting
  /// a second one: two cycles plan from the same state, so both see the same
  /// remote edit and each creates its own conflict copy (editing a note while
  /// a slow sync was running produced several copies of the same version).
  /// A manual call (`force`) is never dropped: it waits for the running cycle
  /// and then runs on its own.
  ///
  /// [overwriteRemote] is set only after the user confirms replacing remote
  /// copies this device has never read (see [overwritePending]).
  Future<int> performSync({
    bool force = false,
    bool overwriteRemote = false,
    void Function(int done, int total)? onProgress,
    Future<String?> Function(String remoteFileId)? requestPassphrase,
    Future<bool> Function(String remoteFileId)? confirmDeleteRemote,
  }) {
    final running = _activeSync;
    if (running != null) {
      // A manual "sync now" asks for a full pass and cannot be swallowed by a
      // cycle that is already planning from an older state, so it waits for
      // it and then runs on its own. An automatic call just joins: a second
      // plan from the same state is exactly what created duplicate copies.
      if (!force) {
        debugPrint(
          '[MemoProvider] performSync(): joining the cycle in progress',
        );
        return running;
      }
      debugPrint(
        '[MemoProvider] performSync(): queued after the cycle in progress',
      );
      return running.then(
        (_) => performSync(
          force: true,
          overwriteRemote: overwriteRemote,
          onProgress: onProgress,
          requestPassphrase: requestPassphrase,
          confirmDeleteRemote: confirmDeleteRemote,
        ),
      );
    }
    _localChangesDuringSync = false;
    late final Future<int> cycle;
    cycle =
        _performSyncOnce(
          force: force,
          overwriteRemote: overwriteRemote,
          onProgress: onProgress,
          requestPassphrase: requestPassphrase,
          confirmDeleteRemote: confirmDeleteRemote,
        ).whenComplete(() {
          if (identical(_activeSync, cycle)) {
            _activeSync = null;
            notifyListeners();
            if (_localChangesDuringSync) {
              _localChangesDuringSync = false;
              _scheduleSync();
            }
          }
        });
    _activeSync = cycle;
    notifyListeners();
    return cycle;
  }

  Future<int> _performSyncOnce({
    bool force = false,
    bool overwriteRemote = false,
    void Function(int done, int total)? onProgress,
    Future<String?> Function(String remoteFileId)? requestPassphrase,
    Future<bool> Function(String remoteFileId)? confirmDeleteRemote,
  }) async {
    final storage = _storage;
    lastSyncNoteCount = 0;
    lastSyncDeletedCount = 0;
    if (storage == null || !storage.isConfigured) return 0;

    // Encryption is configured but the passphrase is not loaded (secure
    // storage unreadable, wrong passphrase, or the app started before it was
    // loaded). Abort before the push: uploading now would write every note in
    // plain text. This used to be checked only before the pull, so a sync in
    // that state uploaded plain-text copies while blocking the download.
    if (storage.encryptionEnabled && !EncryptionService.instance.isEnabled) {
      _syncLog(
        '[MemoProvider] sync refused: encryption is on but no passphrase is '
        'loaded',
      );
      if (!_syncBlockedNoPassphrase) {
        _syncBlockedNoPassphrase = true;
        notifyListeners();
      }
      throw StateError(
        'Encryption enabled but passphrase not configured. '
        'Enter the passphrase in sync settings before syncing.',
      );
    }
    if (_syncBlockedNoPassphrase) {
      _syncBlockedNoPassphrase = false;
      notifyListeners();
    }

    // Rate-limit guard (ignored if force=true)
    if (!force && !storage.syncAllowed) return 0;

    // Images imported before the attachment rows existed are adopted once,
    // before the plan, so the cycle can upload them and the sweep can see them.
    await _adoptStoredAttachments();

    // The tag config goes first: a device that has never seen it needs the
    // names and colours before the notes that carry the tag ids.
    await _syncTagConfig(storage, requestPassphrase: requestPassphrase);

    // Reload memo list from DB to ensure we have the latest data
    // (including notes marked as not synced via UPDATE)
    // Use a direct query to ensure we get the latest data
    _memos =
        await (_db.select(_db.memos)..orderBy([
              (t) => OrderingTerm(
                expression: t.updatedAt,
                mode: OrderingMode.desc,
              ),
            ]))
            .get();
    // Permanent deletions are remembered in their own table, because the memo
    // row is gone. If a row still exists for a tombstoned uuid (a restored
    // database, a backup copied back), it is dropped here instead of being
    // uploaded again: the user deleted it on purpose.
    final tombstones = await _db.getTombstones();
    final tombstonedUuids = tombstones.map((t) => t.uuid).toSet();
    for (final memo in _memos) {
      if (tombstonedUuids.contains(memo.uuid)) {
        await _db.deleteMemoCascading(memo.uuid);
      }
    }
    final localMemos = _memos
        .where((m) => !tombstonedUuids.contains(m.uuid))
        .toList();
    int decryptionFailures = 0;
    // Counts the notes this cycle touched, not the operations: a first sync
    // that downloads 56 notes and re-encodes them used to report 112, which
    // reads as if the library had doubled.
    final touched = <String>{};
    final deleted = <String>{};

    _syncLog(
      '[MemoProvider] sync start: ${localMemos.length} notes, '
      'app=$appVersion, '
      'encryption=${storage.encryptionEnabled}, '
      'passphrase=${EncryptionService.instance.isEnabled ? 'loaded' : 'missing'}',
    );
    for (var memo in localMemos) {
      debugPrint(
        '[MemoProvider] Memo: ${memo.uuid} isSynced=${memo.isSynced}, remoteFileId=${memo.remoteFileId}, colorIndex=${memo.colorIndex}, bgImageIndex=${memo.bgImageIndex}',
      );
    }

    // ---------------------------------------------------------------
    // PLAN: list the remote folder and decide, per note, what changed.
    //
    // The remote storage is a plain folder of JSON files, so the merge rule
    // lives on the client (see sync_merge.dart). A note is dirty when it was
    // edited locally since the last upload; the remote is dirty when its
    // payload timestamp differs from the one recorded at the last sync. The
    // remote file's modified time avoids downloading a note that did not
    // change.
    // ---------------------------------------------------------------
    final remoteByName = <String, RemoteMemoInfo>{};
    var listingOk = false;
    try {
      final remoteMemos = await storage.listRemoteMemos();
      for (final remote in remoteMemos) {
        final uuid = noteUuidFromRemoteName(remote.name);
        if (uuid != null) remoteByName[uuid] = remote;
      }
      listingOk = true;
    } catch (e) {
      _syncLog('[MemoProvider] error listing remotes: $e');
    }

    final localUuids = localMemos.map((m) => m.uuid).toSet();
    final remoteOnly = listingOk
        ? remoteByName.entries
              .where(
                (entry) =>
                    !localUuids.contains(entry.key) &&
                    !tombstonedUuids.contains(entry.key),
              )
              .map((entry) => entry.value)
              .toList()
        : <RemoteMemoInfo>[];

    // A permanent deletion is published as a tombstone in the note's own file.
    // It is written again when something put a note back at that path (an old
    // client re-uploading the version it still held), so the deletion wins
    // instead of the note coming back on every sync.
    final toPublish = <SyncTombstone>[];
    if (listingOk) {
      for (final tombstone in tombstones) {
        final remote = remoteByName[tombstone.uuid];
        if (remote == null) continue;
        if (!tombstone.isUploaded ||
            !sameRemoteInstant(tombstone.remoteRevision, remote.updatedAt)) {
          toPublish.add(tombstone);
        }
      }
    }

    final toUpload = <Memo>[];
    final toInspect = <Memo>[];
    // Remote copies this device has never read. They are only replaced after
    // the user confirms, because the upload destroys content it cannot show.
    final toOverwrite = <Memo>[];
    final pendingOverwrite = <Memo>[];
    for (final memo in localMemos) {
      final remote = remoteByName[memo.uuid];
      if (remote == null) {
        // No remote copy: the note was never uploaded, or another device
        // removed it. Uploading keeps the user's note in the backup.
        if (listingOk || !memo.isSynced) toUpload.add(memo);
        continue;
      }
      if (memo.remoteUpdatedAt == null) {
        // Unknown remote state (a newly selected backend or folder, or a
        // database restored from a backup). The remote copy holds content
        // this device has never read, so replacing it would destroy it: the
        // note waits for the user, and only an explicit confirmation
        // (`overwriteRemote`) uploads it. Whichever way it goes, the remote
        // payload is read first, so an encrypted folder still asks for the
        // passphrase and the replacement is written encrypted.
        if (overwriteRemote) {
          toOverwrite.add(memo);
        } else {
          pendingOverwrite.add(memo);
        }
        continue;
      }
      if (memo.remoteRevision != null &&
          sameRemoteInstant(memo.remoteRevision, remote.updatedAt)) {
        // The remote file did not change since the last sync.
        if (!memo.isSynced) toUpload.add(memo);
        continue;
      }
      // The remote file changed, or its revision is still unknown (a note
      // migrated from an older database): the payload must be read to tell a
      // real edit from a re-upload of the same content.
      toInspect.add(memo);
    }

    for (final memo in toUpload) {
      _syncLog(
        '[MemoProvider] plan upload: ${memo.uuid} '
        '(dirty=${!memo.isSynced}, '
        'remote=${remoteByName.containsKey(memo.uuid)}, '
        'updatedAt=${memo.updatedAt.toUtc().toIso8601String()})',
      );
    }
    for (final memo in toInspect) {
      final remote = remoteByName[memo.uuid]!;
      _syncLog(
        '[MemoProvider] plan inspect: ${memo.uuid} '
        '(dirty=${!memo.isSynced}, '
        'remoteUpdatedAt=${memo.remoteUpdatedAt?.toUtc().toIso8601String()}, '
        'remoteRevision=${memo.remoteRevision?.toUtc().toIso8601String()}, '
        'remoteTime=${remote.updatedAt.toUtc().toIso8601String()})',
      );
    }
    for (final remote in remoteOnly) {
      _syncLog(
        '[MemoProvider] plan download: ${noteUuidFromRemoteName(remote.name)}',
      );
    }
    for (final tombstone in toPublish) {
      _syncLog('[MemoProvider] plan tombstone: ${tombstone.uuid}');
    }
    for (final memo in toOverwrite) {
      _syncLog('[MemoProvider] plan overwrite: ${memo.uuid}');
    }

    var total =
        toUpload.length +
        toInspect.length +
        remoteOnly.length +
        toPublish.length +
        toOverwrite.length;
    var processed = 0;
    void reportProgress() {
      onProgress?.call(processed > total ? total : processed, total);
    }

    reportProgress();

    // ---------------------------------------------------------------
    // DOWNLOAD / INSPECT: bring remote edits in and detect conflicts.
    // Downloads run before uploads so a conflict copy is uploaded in the
    // same cycle.
    // ---------------------------------------------------------------
    _syncPhase = SyncPhase.reading;
    final session = _PassphraseSession(await storage.getEncryptionPassphrase());
    final justUploaded = <String>{};
    final publishedTombstones = <String>{};
    var nextSortIndex = nextTopSortIndex();

    if (toPublish.isNotEmpty) _syncPhase = SyncPhase.publishingDeletions;
    for (final tombstone in toPublish) {
      processed++;
      reportProgress();
      final remote = remoteByName[tombstone.uuid];
      if (remote == null) continue;
      try {
        // Two devices that both know a deleted note used to republish the
        // tombstone forever: each upload moved the revision the other one had
        // recorded, so the other wrote the file again on its next cycle. The
        // deletion is already published when the remote file is a tombstone,
        // so the revision is recorded and nothing is uploaded. A note that
        // came back in its place is still overwritten: the deletion wins.
        //
        // Only a tombstone that is already published is checked: one marked
        // as not uploaded is being rewritten on purpose, because the backend
        // or the encryption setting changed and the copy on the server still
        // belongs to the old configuration.
        if (tombstone.isUploaded) {
          RemoteMemo? current;
          try {
            current = await storage.downloadMemo(remote.remoteFileId);
          } catch (e) {
            _syncLog(
              '[MemoProvider] Tombstone check failed for ${tombstone.uuid}: $e',
            );
          }
          if (current != null && current.tombstone) {
            await (_db.update(
              _db.syncTombstones,
            )..where((t) => t.uuid.equals(tombstone.uuid))).write(
              SyncTombstonesCompanion(
                isUploaded: const Value(true),
                remoteFileId: Value(remote.remoteFileId),
                remoteRevision: Value(remote.updatedAt),
              ),
            );
            _syncLog(
              '[MemoProvider] Tombstone already on the server: '
              '${tombstone.uuid}',
            );
            continue;
          }
        }
        final remoteId = await storage.uploadTombstone(
          tombstone.uuid,
          tombstone.deletedAt,
          remoteFileId: tombstone.remoteFileId,
        );
        await (_db.update(
          _db.syncTombstones,
        )..where((t) => t.uuid.equals(tombstone.uuid))).write(
          SyncTombstonesCompanion(
            isUploaded: const Value(true),
            remoteFileId: Value(remoteId ?? tombstone.remoteFileId),
            remoteRevision: const Value(null),
          ),
        );
        publishedTombstones.add(tombstone.uuid);
        _syncLog('[MemoProvider] Tombstone published: ${tombstone.uuid}');
      } catch (e) {
        _syncLog('[MemoProvider] Tombstone failed for ${tombstone.uuid}: $e');
      }
    }
    _syncPhase = SyncPhase.reading;

    for (final memo in toInspect) {
      final remote = remoteByName[memo.uuid]!;
      processed++;
      reportProgress();
      try {
        final payload = await _downloadRemoteNote(
          storage,
          remote,
          session: session,
          requestPassphrase: requestPassphrase,
          confirmDeleteRemote: confirmDeleteRemote,
          onDecryptionFailure: () {
            decryptionFailures++;
            debugPrint(
              '[MemoProvider] Pull: failed to decrypt ${memo.uuid} '
              '(${remote.remoteFileId})',
            );
          },
        );
        if (payload == null) {
          // Never upload over a remote copy that could not be read: it may
          // hold an edit this device cannot see.
          continue;
        }

        if (payload.tombstone) {
          // Permanently deleted on another device: the note goes away here too,
          // and the tombstone is kept so that file is never downloaded again.
          await _db.recordTombstone(
            uuid: memo.uuid,
            deletedAt: payload.deletedAt ?? payload.memo.updatedAt,
            remoteFileId: remote.remoteFileId,
            remoteRevision: remote.updatedAt,
            isUploaded: true,
          );
          await _db.deleteMemoCascading(memo.uuid);
          deleted.add(memo.uuid);
          _syncLog('[MemoProvider] Deleted on another device: ${memo.uuid}');
          continue;
        }

        final remoteDirty = !sameRemoteInstant(
          payload.memo.updatedAt,
          memo.remoteUpdatedAt,
        );
        final remoteNewer = payload.schema > remotePayloadSchema;
        final decision = decideSyncAction(
          localDirty: !memo.isSynced,
          remoteExists: true,
          remoteDirty: remoteDirty,
          localDeleted: memo.isDeleted,
          remoteDeleted: payload.memo.isDeleted,
        );

        switch (decision) {
          case SyncAction.none:
            await _setRemoteRevision(memo.uuid, remote.updatedAt);
            break;
          case SyncAction.upload:
            toUpload.add(memo);
            break;
          case SyncAction.download:
            final reupload = await _applyRemoteNote(
              storage,
              payload,
              remote: remote,
              sortIndex: memo.sortIndex,
              existing: memo,
            );
            if (reupload != null) toUpload.add(reupload);
            touched.add(memo.uuid);
            _syncLog(
              '[MemoProvider] Pull OK: ${memo.uuid} updated from '
              '${storage.storageName}',
            );
            break;
          case SyncAction.conflict:
            if (remoteNewer) {
              // A newer kMemo wrote the remote copy and this device changed the
              // note too. Neither version is published: the copy cannot be
              // stored without dropping what this build cannot read, and the
              // local edit must not replace a newer payload. The revision is
              // recorded so the next cycle does not download it again; the
              // local note stays dirty and is held by the push guard.
              await _setRemoteRevision(memo.uuid, remote.updatedAt);
              _syncLog(
                '[MemoProvider] Conflict on ${memo.uuid} left alone: remote '
                'payload is schema ${payload.schema}',
              );
              break;
            }
            final copy = await _saveConflictCopy(
              payload,
              sortIndex: nextSortIndex--,
            );
            // The remote version is now stored as a separate note, so this
            // device has handled it: recording it prevents a second copy of
            // the same version if the upload below fails and a later cycle
            // inspects that payload again.
            await _setRemoteUpdatedAt(memo.uuid, payload.memo.updatedAt);
            // The local note stays canonical and is uploaded; the remote
            // version survives as a separate note.
            toUpload.add(memo);
            toUpload.add(copy);
            touched.add(memo.uuid);
            _syncLog(
              '[MemoProvider] Conflict on ${memo.uuid}: local kept '
              '(local updatedAt ${memo.updatedAt.toUtc().toIso8601String()}, '
              'remote updatedAt '
              '${payload.memo.updatedAt.toUtc().toIso8601String()}), '
              'remote version saved as ${copy.uuid}',
            );
            break;
        }
      } catch (e) {
        debugPrint('[MemoProvider] error inspecting memo ${memo.uuid}: $e');
      }
    }

    // Remote notes this device has never seen.
    for (final remote in remoteOnly) {
      final memoUuid = noteUuidFromRemoteName(remote.name)!;
      processed++;
      reportProgress();
      try {
        final payload = await _downloadRemoteNote(
          storage,
          remote,
          session: session,
          requestPassphrase: requestPassphrase,
          confirmDeleteRemote: confirmDeleteRemote,
          onDecryptionFailure: () {
            decryptionFailures++;
            debugPrint(
              '[MemoProvider] Pull: failed to decrypt $memoUuid '
              '(${remote.remoteFileId})',
            );
          },
        );
        if (payload == null) continue;

        if (payload.tombstone) {
          // A note this device never had was deleted for good elsewhere. The
          // tombstone is stored so the file is not downloaded if it reappears.
          await _db.recordTombstone(
            uuid: memoUuid,
            deletedAt: payload.deletedAt ?? payload.memo.updatedAt,
            remoteFileId: remote.remoteFileId,
            remoteRevision: remote.updatedAt,
            isUploaded: true,
          );
          _syncLog('[MemoProvider] Tombstone noted: $memoUuid');
          continue;
        }

        final reupload = await _applyRemoteNote(
          storage,
          payload,
          remote: remote,
          sortIndex: nextSortIndex--,
        );
        if (reupload != null) toUpload.add(reupload);
        touched.add(memoUuid);
        if (payload.schema > remotePayloadSchema) {
          _syncLog(
            '[MemoProvider] Pull OK: $memoUuid downloaded from '
            '${storage.storageName} (newer payload, schema ${payload.schema})',
          );
        } else {
          _syncLog(
            '[MemoProvider] Pull OK: $memoUuid downloaded from '
            '${storage.storageName}',
          );
        }
      } catch (e) {
        _syncLog('[MemoProvider] error downloading memo $memoUuid: $e');
      }
    }

    // The user confirmed replacing remote copies this device has never read.
    // Read them first: that is how an encrypted folder is detected and the
    // passphrase adopted before anything is written, and a copy that cannot be
    // decrypted is never overwritten.
    var replaced = 0;
    for (final memo in toOverwrite) {
      final remote = remoteByName[memo.uuid]!;
      processed++;
      reportProgress();
      try {
        final payload = await _downloadRemoteNote(
          storage,
          remote,
          session: session,
          requestPassphrase: requestPassphrase,
          confirmDeleteRemote: confirmDeleteRemote,
          onDecryptionFailure: () {
            decryptionFailures++;
            debugPrint(
              '[MemoProvider] Overwrite: failed to decrypt ${memo.uuid} '
              '(${remote.remoteFileId})',
            );
          },
        );
        if (payload == null) {
          // Unreadable: keep both sides as they are instead of destroying a
          // copy this device could not even read.
          continue;
        }
        if (payload.schema > remotePayloadSchema) {
          // The remote copy was written by a newer kMemo: replacing it would
          // drop what this build cannot read, even with the user's consent.
          // It stays pending, and the home banner asks for an app update.
          _syncLog(
            '[MemoProvider] Overwrite refused for ${memo.uuid}: remote payload '
            'is schema ${payload.schema}',
          );
          continue;
        }
        toUpload.add(memo);
        replaced++;
        _syncLog(
          '[MemoProvider] Overwrite confirmed: ${memo.uuid} replaces '
          '${remote.remoteFileId}',
        );
      } catch (e) {
        _syncLog(
          '[MemoProvider] error reading the remote copy of ${memo.uuid}: $e',
        );
      }
    }

    // ---------------------------------------------------------------
    // PUSH: upload local changes and the conflict copies.
    // ---------------------------------------------------------------
    // The push gets its own phase and its own total: reusing the read progress
    // made the bar jump from 12 / 12 to 12 / 24 and then sit at 100% while the
    // uploads ran. The reads above can add notes to the push (the confirmed
    // overwrite, a download that has to be re-encoded, a conflict copy).
    _syncPhase = SyncPhase.uploading;
    processed = 0;
    total = toUpload.length;
    // Images of the notes published in this cycle: their remote file may have
    // been deleted by another device's sweep, and the note now points at it.
    final publishedImageIds = <String>{};
    reportProgress();
    _syncLog(
      '[MemoProvider] plan: ${toUpload.length} upload, '
      '${toInspect.length} inspect, ${remoteOnly.length} remote-only, '
      '${toPublish.length} tombstones, ${toOverwrite.length} overwrite',
    );
    for (final memo in toUpload) {
      processed++;
      reportProgress();
      if ((memo.remoteSchema ?? 0) > remotePayloadSchema) {
        // The remote copy was written by a newer kMemo. Publishing this one
        // would claim an older format and could drop fields this build does
        // not read, so the note stays local until the app is updated.
        _syncLog(
          '[MemoProvider] Push skipped (newer payload): ${memo.uuid} '
          '(schema ${memo.remoteSchema})',
        );
        continue;
      }
      try {
        debugPrint(
          '[MemoProvider] Push: ${memo.uuid} (isSynced=${memo.isSynced}, '
          'remoteFileId=${memo.remoteFileId}, '
          'encryption=${storage.encryptionEnabled})',
        );
        final blocks = await _db.getBlocksForMemo(memo.uuid);
        final tags = await _db.tagsForMemo(memo.uuid);
        final remoteId = await storage.uploadMemo(
          memo,
          blocks,
          tags: [for (final tag in tags) tag.id],
        );
        for (final path in attachmentPathsFromJson(memo.imageAttachments)) {
          final attachmentId = attachmentIdFromPath(path);
          if (attachmentId.isNotEmpty) publishedImageIds.add(attachmentId);
        }

        // Record the payload that was just written even if the note changed
        // during the upload, so the next sync does not mistake our own upload
        // for a remote edit.
        await (_db.update(
          _db.memos,
        )..where((t) => t.uuid.equals(memo.uuid))).write(
          MemosCompanion(
            remoteFileId: Value(remoteId ?? memo.remoteFileId),
            remoteUpdatedAt: Value(memo.updatedAt),
            remoteRevision: const Value(null),
            remoteSchema: const Value(remotePayloadSchema),
          ),
        );
        // Clear the dirty flag only when the note did not change while it was
        // uploading; otherwise the newer edit would never be uploaded.
        final cleared = await (_db.update(_db.memos)..where(
              (t) =>
                  t.uuid.equals(memo.uuid) &
                  t.updatedAt.equals(memo.updatedAt) &
                  t.isSynced.equals(false),
            ))
            .write(const MemosCompanion(isSynced: Value(true)));
        justUploaded.add(memo.uuid);
        touched.add(memo.uuid);
        _syncLog('[MemoProvider] Push OK: ${memo.uuid}');
        if (cleared == 0) {
          _syncLog(
            '[MemoProvider] Push kept dirty: ${memo.uuid} changed during upload',
          );
        }
      } catch (e) {
        _syncLog('[MemoProvider] Push failed for ${memo.uuid}: $e');
      }
    }

    // The upload changed the remote file's modified time, which the server
    // reports only in a listing. One extra listing records it, so the next
    // sync does not re-download our own upload.
    if (justUploaded.isNotEmpty || publishedTombstones.isNotEmpty) {
      try {
        final after = await storage.listRemoteMemos();
        final byUuid = <String, RemoteMemoInfo>{};
        for (final remote in after) {
          final uuid = noteUuidFromRemoteName(remote.name);
          if (uuid != null) byUuid[uuid] = remote;
        }
        await _db.batch((batch) {
          for (final uuid in justUploaded) {
            final remote = byUuid[uuid];
            if (remote == null) continue;
            batch.update(
              _db.memos,
              MemosCompanion(remoteRevision: Value(remote.updatedAt)),
              where: (t) => t.uuid.equals(uuid),
            );
          }
          for (final uuid in publishedTombstones) {
            final remote = byUuid[uuid];
            if (remote == null) continue;
            batch.update(
              _db.syncTombstones,
              SyncTombstonesCompanion(remoteRevision: Value(remote.updatedAt)),
              where: (t) => t.uuid.equals(uuid),
            );
          }
        });
      } catch (e) {
        _syncLog('[MemoProvider] error refreshing remote revisions: $e');
      }
    }

    // Remember the failures so the home screen can warn the user: an automatic
    // sync cannot ask for the passphrase, and until it is fixed those notes
    // stay out of sync without any visible sign.
    if (_undecryptableNotes != decryptionFailures) {
      _undecryptableNotes = decryptionFailures;
      notifyListeners();
    }
    // Notes still waiting for a decision: the ones this cycle left alone plus
    // the ones the user confirmed but could not be read (they stay as they are
    // and are asked again).
    final stillPending =
        pendingOverwrite.length + (toOverwrite.length - replaced);

    // ---------------------------------------------------------------
    // ATTACHMENTS: publish the new image files, fetch the missing ones and
    // delete what no note references any more.
    // ---------------------------------------------------------------
    // Wrapped so an unexpected failure in the image pass can never abort the
    // cycle with the progress phase still marked as running.
    var attachmentFailures = 0;
    try {
      attachmentFailures = await _syncAttachments(
        storage,
        onProgress: onProgress,
        publishedImageIds: publishedImageIds,
      );
    } catch (e) {
      _syncLog('[MemoProvider] attachments: sync failed ($e)');
    }
    try {
      await _sweepAttachments(
        storage,
        complete: listingOk && decryptionFailures == 0 && stillPending == 0,
      );
    } catch (e) {
      _syncLog('[MemoProvider] attachments: sweep failed ($e)');
    }

    if (_overwritePending != stillPending) {
      _overwritePending = stillPending;
      notifyListeners();
    }

    _syncPhase = SyncPhase.idle;
    onProgress?.call(total, total);
    storage.markSyncedNow();
    lastSyncNoteCount = touched.length;
    lastSyncDeletedCount = deleted.length;
    _syncLog(
      '[MemoProvider] sync done: ${touched.length} notes touched, '
      '${deleted.length} deleted here, '
      '$decryptionFailures unreadable, $attachmentFailures attachments '
      'unreadable',
    );
    return decryptionFailures;
  }

  /// Publishes the new image files and fetches the ones this device misses.
  ///
  /// Returns the number of files that could not be read (a missing passphrase
  /// or a corrupted file), which also tells the sweep that the reference set of
  /// this cycle is incomplete.
  Future<int> _syncAttachments(
    StorageRepository storage, {
    void Function(int done, int total)? onProgress,
    Set<String> publishedImageIds = const {},
  }) async {
    if (!storage.supportsAttachments) return 0;

    final memos = await _db.select(_db.memos).get();
    final known = await _db.getAttachmentRows();
    final hasReferences = memos.any(
      (memo) => attachmentPathsFromJson(memo.imageAttachments).isNotEmpty,
    );
    // Nothing to publish and nothing to fetch: leave the filesystem alone. The
    // path provider call is the expensive part of this pass, and a library
    // without images must not pay for it on every sync.
    if (known.isEmpty && !hasReferences) return 0;

    final service = _attachmentServiceFactory();
    try {
      // Without the app support folder the paths cannot be resolved, so there
      // is nothing to read or write here (and a test without a path provider
      // must not break the whole cycle).
      await service.ensureBaseDir();
    } catch (e) {
      _syncLog('[MemoProvider] attachments: no storage folder ($e)');
      return 0;
    }
    var failures = 0;

    // ---- Download ----
    // Every file a local note references but this device does not have. Read
    // from the database, not from the in-memory list, so a note downloaded or
    // copied earlier in this cycle is included.

    final missing = <({String memoUuid, String attachmentId, String path})>[];
    final alreadyQueued = <String>{};
    for (final memo in memos) {
      for (final path in attachmentPathsFromJson(memo.imageAttachments)) {
        final id = attachmentIdFromPath(path);
        if (id.isEmpty) continue;
        if (await File(service.resolve(path)).exists()) continue;
        // Two notes can share an image (a duplicate or a conflict copy): the
        // file is downloaded once, not once per reference.
        if (!alreadyQueued.add(id)) continue;
        missing.add((memoUuid: memo.uuid, attachmentId: id, path: path));
      }
    }

    _syncPhase = SyncPhase.downloadingImages;
    var done = 0;
    onProgress?.call(0, missing.length);
    for (final item in missing) {
      done++;
      try {
        final raw = await storage.downloadAttachment(item.attachmentId);
        final bytes = decodeAttachment(raw);
        if (bytes == null) {
          failures++;
          _syncLog(
            '[MemoProvider] attachment ${item.attachmentId}: cannot decrypt',
          );
          continue;
        }
        final extension = ImageAttachmentService.extensionFor(bytes);
        if (extension == null) {
          failures++;
          _syncLog(
            '[MemoProvider] attachment ${item.attachmentId}: not a JPEG or PNG',
          );
          continue;
        }
        // Stored where the note already points, not under the note's own
        // uuid: a duplicate or a conflict copy keeps the folder of the note
        // the image was imported for.
        final stored = await service.storeDownloaded(
          relativePath: item.path,
          bytes: bytes,
        );
        await _db.insertAttachmentRowIfMissing(
          attachmentId: item.attachmentId,
          memoUuid: item.memoUuid,
          relativePath: stored,
        );
        // The remote copy exists, so there is nothing to upload: the row only
        // records the encryption setting it was written with.
        await _db.markAttachmentUploaded(
          item.attachmentId,
          encrypted: attachmentLooksEncrypted(raw),
        );
        _syncLog(
          '[MemoProvider] attachment ${item.attachmentId}: downloaded '
          '(${bytes.length} bytes, $extension)',
        );
      } on RemoteHttpException catch (e) {
        if (e.statusCode == 404) {
          _syncLog(
            '[MemoProvider] attachment ${item.attachmentId}: missing on the '
            'server',
          );
        } else {
          _syncLog(
            '[MemoProvider] attachment ${item.attachmentId}: download failed '
            '($e)',
          );
        }
      } catch (e) {
        _syncLog(
          '[MemoProvider] attachment ${item.attachmentId}: download failed '
          '($e)',
        );
      }
      onProgress?.call(done, missing.length);
    }

    // ---- Repair the images of the notes just published ----
    // The remote file may have been deleted by another device's sweep while
    // this one kept the note. Without this, the note would reference an image
    // that only exists here, and every other device would show a broken slot.
    await _restorePublishedImages(storage, publishedImageIds);

    // ---- Upload ----
    // A file whose remote copy was written with a different encryption setting
    // is uploaded again, the same rule the note payload follows.
    await _db.markAttachmentsWithDifferentEncryption(storage.encryptionEnabled);
    final pending = await (_db.select(
      _db.attachmentSync,
    )..where((t) => t.isUploaded.equals(false))).get();

    _syncPhase = SyncPhase.uploadingImages;
    done = 0;
    onProgress?.call(0, pending.length);
    for (final row in pending) {
      done++;
      try {
        final file = File(service.resolve(row.relativePath));
        if (!await file.exists()) {
          _syncLog(
            '[MemoProvider] attachment ${row.attachmentId}: local file is '
            'gone, skipping',
          );
          continue;
        }
        final bytes = encodeAttachment(
          await service.readStored(row.relativePath),
          encryptionRequired: storage.encryptionEnabled,
        );
        final remoteId = await storage.uploadAttachment(
          row.attachmentId,
          bytes,
        );
        await _db.markAttachmentUploaded(
          row.attachmentId,
          remoteFileId: remoteId,
          encrypted: storage.encryptionEnabled,
        );
        _syncLog(
          '[MemoProvider] attachment ${row.attachmentId}: uploaded '
          '(${bytes.length} bytes)',
        );
      } on RemoteHttpException catch (e) {
        _syncLog(
          '[MemoProvider] attachment ${row.attachmentId}: upload failed ($e)',
        );
        if (e.statusCode == 429) {
          // Rate limit: the rest waits for the next cycle instead of burning
          // the budget on retries that cannot succeed now.
          _syncLog(
            '[MemoProvider] attachment uploads paused by the rate limit',
          );
          break;
        }
      } catch (e) {
        _syncLog(
          '[MemoProvider] attachment ${row.attachmentId}: upload failed ($e)',
        );
      }
      onProgress?.call(done, pending.length);
    }
    return failures;
  }

  /// Puts back the images of the notes published in this cycle that the server
  /// no longer holds.
  ///
  /// One listing, only when a note with images was uploaded: the sweep of
  /// another device may have deleted the file during this one's offline
  /// period, and the note that still references it must not point at nothing.
  /// A file this device never published is left to the normal pass.
  Future<void> _restorePublishedImages(
    StorageRepository storage,
    Set<String> publishedImageIds,
  ) async {
    if (publishedImageIds.isEmpty) return;
    final remoteIds = <String>{};
    try {
      for (final info in await storage.listRemoteAttachments()) {
        final id = attachmentIdFromRemoteName(info.name);
        if (id != null) remoteIds.add(id);
      }
    } catch (e) {
      // A listing failure only postpones the repair.
      _syncLog('[MemoProvider] attachment repair: cannot list: $e');
      return;
    }
    for (final id in publishedImageIds) {
      if (remoteIds.contains(id)) continue;
      await _db.markAttachmentForUpload(id);
      _syncLog(
        '[MemoProvider] attachment $id: missing on the server, queueing it '
        'again',
      );
    }
  }

  /// Deletes the image files no note references any more.
  ///
  /// [complete] is false when the cycle could not read a note (or left one
  /// waiting for a decision): the reference set would then be incomplete, and
  /// deleting on it would destroy an image another device still uses.
  ///
  /// A file is only deleted after it stayed unreferenced for the configured
  /// delay (Settings, Notes, Images), which covers a device that has not synced
  /// the note that still uses it. The remote copy goes first: if that fails, the
  /// local file and the row stay and the next cycle tries again.
  Future<int> _sweepAttachments(
    StorageRepository storage, {
    required bool complete,
    bool ignoreDelay = false,
  }) async {
    if (!complete || !storage.supportsAttachments) return 0;

    final rows = await _db.getAttachmentRows();
    if (rows.isEmpty) return 0;

    final prefs = await SharedPreferences.getInstance();
    final retentionDays = prefs.getInt(kImageOrphanRetentionDaysKey) ?? 1;
    if (retentionDays <= 0 && !ignoreDelay) return 0; // "never"

    final referenced = <String>{};
    for (final memo in await _db.select(_db.memos).get()) {
      for (final path in attachmentPathsFromJson(memo.imageAttachments)) {
        referenced.add(attachmentIdFromPath(path));
      }
    }

    final now = DateTime.now().toUtc();
    final retention = Duration(days: retentionDays);
    final candidates = <AttachmentSyncData>[];
    for (final row in rows) {
      if (referenced.contains(row.attachmentId)) {
        // Used again (a device re-published an older version of the note):
        // the countdown is discarded.
        if (row.firstUnreferencedAt != null) {
          await _db.setAttachmentUnreferencedAt(row.attachmentId, null);
        }
        continue;
      }
      if (ignoreDelay) {
        // The user asked for the cleanup now: the delay only exists to give a
        // device that has not synced yet the time to publish its note.
        candidates.add(row);
        continue;
      }
      final since = row.firstUnreferencedAt;
      if (since == null) {
        await _db.setAttachmentUnreferencedAt(row.attachmentId, now);
        continue;
      }
      if (now.difference(since.toUtc()) >= retention) {
        candidates.add(row);
      }
    }
    if (candidates.isEmpty) return 0;

    // One listing resolves the remote ids: a file this device only downloaded
    // never stored one.
    final remoteIds = <String, String>{};
    try {
      for (final info in await storage.listRemoteAttachments()) {
        final id = attachmentIdFromRemoteName(info.name);
        if (id != null) remoteIds[id] = info.remoteFileId;
      }
    } catch (e) {
      _syncLog('[MemoProvider] sweep: cannot list the attachments folder: $e');
      return 0;
    }

    final service = _attachmentServiceFactory();
    try {
      await service.ensureBaseDir();
    } catch (_) {
      return 0;
    }
    var deleted = 0;
    for (final row in candidates) {
      final remoteId = row.remoteFileId ?? remoteIds[row.attachmentId];
      if (remoteId != null) {
        try {
          await storage.deleteAttachment(remoteId);
        } catch (e) {
          _syncLog(
            '[MemoProvider] sweep: cannot delete ${row.attachmentId} on the '
            'server: $e',
          );
          continue;
        }
      }
      try {
        await service.delete(row.relativePath);
      } catch (_) {
        // Already gone, or no permission: the row still has to go.
      }
      await _db.deleteAttachmentRow(row.attachmentId);
      deleted++;
      _syncLog(
        '[MemoProvider] sweep: deleted unreferenced attachment '
        '${row.attachmentId}',
      );
    }
    return deleted;
  }

  /// Deletes every image no note uses, ignoring the configured delay.
  ///
  /// The manual cleanup in Settings, which is also how the sweep can be checked
  /// without waiting a day. Returns the number of files deleted, -1 when no
  /// backend is configured (the file is on the server too, so it has to be
  /// removed there first) or -2 when a note could not be read, because the
  /// reference set of this device is then incomplete.
  Future<int> deleteUnusedAttachmentsNow() async {
    final storage = _storage;
    if (storage == null || !storage.isConfigured) return -1;
    if (_undecryptableNotes > 0 || _overwritePending > 0) return -2;
    return _sweepAttachments(storage, complete: true, ignoreDelay: true);
  }

  /// Downloads [remote], asking for a passphrase when the note cannot be read.
  ///
  /// Returns null when the note could not be decrypted, after offering to
  /// delete the remote file. [onDecryptionFailure] is called once per failure.
  Future<RemoteMemo?> _downloadRemoteNote(
    StorageRepository storage,
    RemoteMemoInfo remote, {
    required _PassphraseSession session,
    required Future<String?> Function(String remoteFileId)? requestPassphrase,
    required Future<bool> Function(String remoteFileId)? confirmDeleteRemote,
    required void Function() onDecryptionFailure,
  }) async {
    RemoteMemo? remoteMemo = await storage.downloadMemo(remote.remoteFileId);

    // If decryption failed, try the passphrase that already worked for a
    // previous note before asking the user again.
    if (remoteMemo == null && requestPassphrase != null) {
      final wasEnabled = EncryptionService.instance.isEnabled;

      if (session.userPassphrase != null &&
          session.userPassphrase!.isNotEmpty) {
        EncryptionService.instance.enable(session.userPassphrase!);
        remoteMemo = await storage.downloadMemo(remote.remoteFileId);
      }

      var attempts = 0;
      while (remoteMemo == null && attempts < 2) {
        attempts++;
        final pass = await requestPassphrase(remote.remoteFileId);
        if (pass == null || pass.isEmpty) break; // ignore
        EncryptionService.instance.enable(pass);
        remoteMemo = await storage.downloadMemo(remote.remoteFileId);
        if (remoteMemo != null && pass != session.userPassphrase) {
          session.userPassphrase = pass;
          await _adoptRemoteEncryption(storage, pass);
        }
      }

      // Restore the state the cycle had before the prompt, but keep the
      // passphrase that just decrypted a note when this backend writes
      // encrypted notes: dropping it (the old behaviour) made the push below
      // impossible, so the note stayed on this device forever.
      if (storage.encryptionEnabled && session.userPassphrase != null) {
        EncryptionService.instance.enable(session.userPassphrase!);
      } else if (wasEnabled) {
        final generalPass = session.generalPass;
        if (generalPass != null && generalPass.isNotEmpty) {
          EncryptionService.instance.enable(generalPass);
        }
      } else {
        EncryptionService.instance.disable();
      }
    }

    if (remoteMemo == null) {
      onDecryptionFailure();
      if (confirmDeleteRemote != null) {
        final delete = await confirmDeleteRemote(remote.remoteFileId);
        if (delete) {
          await storage.deleteMemo(remote.remoteFileId);
          debugPrint('[MemoProvider] Pull: remote note ${remote.name} deleted');
        }
      }
    }
    return remoteMemo;
  }

  /// Saves a downloaded note locally, replacing the local content.
  ///
  /// Returns the note when it must be uploaded again, because the remote copy
  /// was written with a different encryption setting; returns null otherwise.
  /// Without this check a plain download would create a new version of the
  /// same note on every sync.
  /// Records the link previews the user removed on a note.
  ///
  /// The list travels in the note payload, so the removal reaches every device
  /// (the preview metadata itself stays a local cache).
  Future<void> setLinkPreviewRemoved(String memoUuid, Set<String> urls) async {
    final sorted = urls.toList()..sort();
    await _db.updateMemoRemovedLinkPreviews(memoUuid, jsonEncode(sorted));
    _scheduleSync();
  }

  Future<Memo?> _applyRemoteNote(
    StorageRepository storage,
    RemoteMemo payload, {
    required RemoteMemoInfo remote,
    required int sortIndex,
    Memo? existing,
  }) async {
    // Only a plain remote copy is rewritten, when encryption is on now (the
    // user enabled it after the notes were uploaded). The opposite case — an
    // encrypted remote copy while this device has encryption off — is not a
    // re-encode: it is an encrypted folder that this device just met, and
    // rewriting it would publish every note in plain text. _adoptRemoteEncryption
    // turns encryption on instead, so that case no longer reaches this line.
    //
    // A payload written by a newer kMemo is never rewritten either: this build
    // would write it back with an older schema, losing what it cannot read.
    // The highest schema this device has seen for the note is kept, so an old
    // client that edits it later cannot make the note look uploadable here.
    final storedSchema = existing?.remoteSchema ?? 0;
    final effectiveSchema = payload.schema > storedSchema
        ? payload.schema
        : storedSchema;
    final newerPayload = effectiveSchema > remotePayloadSchema;
    final needsReencode =
        storage.encryptionEnabled && !payload.wasEncrypted && !newerPayload;
    if (newerPayload && storage.encryptionEnabled && !payload.wasEncrypted) {
      _syncLog(
        '[MemoProvider] Re-encode skipped for ${payload.memo.uuid}: remote '
        'payload is schema $effectiveSchema and was written in plain text',
      );
    }

    // A payload written by an older client arrives without the fields that
    // client did not know. They are kept from the copy this device already
    // read, which is the only way an edit on the old device cannot erase a
    // newer version's data.
    String? extras = payload.memo.remoteExtras;
    if (existing != null && payload.schema < storedSchema) {
      extras = encodePayloadExtras(
        mergePayloadExtras(
          decodePayloadExtras(existing.remoteExtras),
          decodePayloadExtras(extras),
        ),
      );
    }

    final patched = payload.memo.copyWith(
      isSynced: !needsReencode,
      sortIndex: sortIndex,
      remoteFileId: Value(remote.remoteFileId),
      remoteUpdatedAt: Value(payload.memo.updatedAt),
      remoteRevision: Value(remote.updatedAt),
      remoteSchema: Value(effectiveSchema),
      remoteExtras: Value(extras),
    );
    await _db.saveMemoWithBlocks(
      patched,
      payload.blocks,
      replaceBlocks: true,
      writeSyncBookkeeping: true,
    );
    await applyRemoteTags(patched.uuid, payload.tags);
    return needsReencode ? patched : null;
  }

  /// Turns encryption on because the remote folder holds encrypted notes.
  ///
  /// Rewriting those notes with the encryption off would publish the user's
  /// notes in plain text; the passphrase that just decrypted one of them is the
  /// folder's, so it becomes this backend's passphrase and the remote files are
  /// left as they are.
  Future<void> _adoptRemoteEncryption(
    StorageRepository storage,
    String passphrase,
  ) async {
    if (storage.encryptionEnabled) return;
    final stored = await storage.adoptEncryption(passphrase);
    // The folder is encrypted from now on: mark the tombstones and the image
    // files for rewriting too, so anything written while the backend had no
    // passphrase is replaced by an encrypted copy on the next cycle (same rule
    // as the settings change). Leaving an image plain would publish it.
    await _db.customStatement('UPDATE sync_tombstones SET is_uploaded = 0');
    await _db.customStatement('UPDATE attachment_sync SET is_uploaded = 0');
    _syncLog(
      '[MemoProvider] encryption adopted: the remote notes are encrypted '
      '(passphrase ${stored ? 'stored' : 'NOT stored'})',
    );
  }

  /// Stores the remote version of a conflicting note as a separate note.
  ///
  /// The local note stays canonical (same uuid, same remote file); the copy
  /// gets a new uuid, no remote id and no sync bookkeeping, so it is uploaded
  /// as a new note and can never delete the original remote file.
  Future<Memo> _saveConflictCopy(
    RemoteMemo payload, {
    required int sortIndex,
  }) async {
    final now = nextMemoTimestamp(null, DateTime.now().toUtc());
    final suffix = await _localizedConflictSuffix();
    final title = payload.memo.title.trim();
    // The copy gets new block ids; the unknown parts of the payload are
    // re-keyed to them so a block type this build does not know survives.
    final blockIds = <String, String>{
      for (final b in payload.blocks) b.uuid: _uuid.v4(),
    };
    final copy = payload.memo.copyWith(
      uuid: _uuid.v4(),
      title: title.isEmpty ? suffix : '$title $suffix',
      createdAt: now,
      updatedAt: now,
      isSynced: false,
      // The copy is a new note: it must not inherit the remote file of the
      // original (deleting the copy would delete the original's remote file),
      // the sync bookkeeping, or the pinned state (it lands at the top of the
      // non-pinned section instead of reordering the pinned ones).
      isPinned: false,
      sortIndex: sortIndex,
      // A copy of a note that was in the trash starts its own countdown here,
      // so the automatic cleanup can reach it too.
      deletedAt: payload.memo.isDeleted ? Value(now) : const Value(null),
      remoteFileId: const Value(null),
      remoteUpdatedAt: const Value(null),
      remoteRevision: const Value(null),
      remoteExtras: Value(
        remapBlockExtras(payload.memo.remoteExtras, blockIds),
      ),
    );
    final blocks = payload.blocks
        .map(
          (b) => Block(
            id: 0,
            uuid: blockIds[b.uuid]!,
            memoUuid: copy.uuid,
            type: b.type,
            content: b.content,
            sortOrder: b.sortOrder,
            isDeleted: b.isDeleted,
          ),
        )
        .toList();
    await _db.saveMemoWithBlocks(copy, blocks);
    await applyRemoteTags(copy.uuid, payload.tags);
    return copy;
  }

  /// Records the remote file's modified time for [uuid], so the next sync can
  /// skip a note that did not change without downloading it.
  Future<void> _setRemoteRevision(String uuid, DateTime revision) async {
    await (_db.update(_db.memos)..where((t) => t.uuid.equals(uuid))).write(
      MemosCompanion(remoteRevision: Value(revision)),
    );
  }

  /// Records the remote payload timestamp this device last handled for [uuid].
  ///
  /// Set right after a conflict copy is stored: the remote version has been
  /// accounted for, so a later cycle that inspects the same payload must not
  /// save another copy of it.
  Future<void> _setRemoteUpdatedAt(String uuid, DateTime value) async {
    await (_db.update(_db.memos)..where((t) => t.uuid.equals(uuid))).write(
      MemosCompanion(remoteUpdatedAt: Value(value)),
    );
  }

  Future<void> archiveMultiple(List<String> uuids) async {
    for (var id in uuids) {
      await _db.updateMemoArchiveStatus(id, true);
    }
    _scheduleSync();
  }

  Future<void> archiveMemoStatus(String memoUuid, bool isArchived) async {
    await _db.updateMemoArchiveStatus(memoUuid, isArchived);
    _scheduleSync();
  }

  // Mark as deleted (send to trash)
  Future<void> softDeleteMultiple(List<String> uuids) async {
    debugPrint(
      '[MemoProvider] softDeleteMultiple: ${uuids.length} uuids: $uuids',
    );
    debugPrint('[MemoProvider] _memos count: ${_memos.length}');
    if (uuids.isEmpty) {
      debugPrint('[MemoProvider] softDeleteMultiple: nothing to delete');
      return;
    }
    // Sending to the trash keeps the remote file: it is only deleted from
    // kDrive when the note is permanently removed (trash screen). The flag is
    // part of the payload, so updateMemoState marks the note as unsynced and
    // moves its timestamp, which is how the other devices download it already
    // flagged as being in the trash. The note is addressed by uuid, so the
    // action also works before the provider has loaded it.
    // `deletedAt` starts the countdown of the automatic cleanup. It is local
    // and never part of the payload: each device starts its own when it sees
    // the note in the trash.
    final now = DateTime.now().toUtc();
    for (final id in uuids) {
      await _db.updateMemoState(
        id,
        MemosCompanion(isDeleted: const Value(true), deletedAt: Value(now)),
      );
      debugPrint('[MemoProvider] softDeleteMultiple: saved $id isDeleted=true');
    }
    _scheduleSync();
  }

  // Restore from trash
  Future<void> restoreMultiple(List<String> uuids) async {
    for (final id in uuids) {
      // Restoring uploads the un-deleted state so the remote copy no longer
      // reports the note as being in the trash. The timestamp moves too, or
      // the other device would compare it, see no change and keep the note in
      // its trash.
      await _db.updateMemoState(
        id,
        const MemosCompanion(isDeleted: Value(false), deletedAt: Value(null)),
      );
    }
    _scheduleSync();
  }

  // Permanently delete from database
  Future<void> deleteMultiplePermanent(List<String> uuids) async {
    final deletedAt = DateTime.now().toUtc();
    for (final id in uuids) {
      // The stored row is authoritative. The in-memory list can lag behind a
      // write that has not reached the stream yet, and reading a stale
      // `remoteFileId` from it would skip the tombstone and let the note come
      // back on the other devices. The cached note is the fallback for a row
      // that is already gone, so the call never throws.
      final memo =
          await (_db.select(
            _db.memos,
          )..where((t) => t.uuid.equals(id))).getSingleOrNull() ??
          _memos.cast<Memo?>().firstWhere(
            (m) => m?.uuid == id,
            orElse: () => null,
          );
      // Removing the remote file would be invisible to every other device,
      // which would then see "no remote copy" and upload the note back. The
      // deletion is published as a tombstone under the same file name instead
      // (see SyncTombstones), so every device can delete the note too.
      if (memo?.remoteFileId != null) {
        await _db.recordTombstone(
          uuid: id,
          deletedAt: deletedAt,
          remoteFileId: memo!.remoteFileId,
        );
      }
      await _db.deleteMemoCascading(id);
    }
    _scheduleSync();
  }

  /// Deletes for good the notes that have been in the trash for longer than the
  /// retention the user chose.
  ///
  /// The retention is read here, like the home sort preferences, so the screens
  /// only have to call this. `0` means "never delete" and leaves the trash
  /// alone. The notes go through [deleteMultiplePermanent], so the deletion is
  /// published as a tombstone and the other devices remove their copy too.
  /// Returns the number of notes that were removed.
  Future<int> purgeExpiredTrash() async {
    int days;
    try {
      final prefs = await SharedPreferences.getInstance();
      days = prefs.getInt(kTrashRetentionDaysKey) ?? kTrashRetentionDefaultDays;
    } catch (_) {
      days = kTrashRetentionDefaultDays;
    }
    if (days <= 0) return 0;

    final cutoff = DateTime.now().toUtc().subtract(Duration(days: days));
    final expired =
        await (_db.select(_db.memos)..where(
              (t) =>
                  t.isDeleted.equals(true) &
                  t.deletedAt.isSmallerThanValue(cutoff),
            ))
            .get();
    if (expired.isEmpty) return 0;

    await deleteMultiplePermanent(expired.map((m) => m.uuid).toList());
    _syncLog(
      '[MemoProvider] trash purge: ${expired.length} note(s) older than '
      '$days day(s)',
    );
    return expired.length;
  }

  /// Removes every note from this device (active, archived and in the trash)
  /// without touching the server.
  ///
  /// Nothing is published: no tombstone is recorded and no sync is scheduled,
  /// so the notes are simply forgotten here, as if this device had never read
  /// them. Notes that are still on the server are downloaded again by the next
  /// sync. Used by the "delete all notes" action.
  ///
  /// Returns the number of notes that were removed.
  Future<int> deleteAllNotesLocally() async {
    final count = _memos.length;
    if (count == 0) return 0;
    _syncDebounce?.cancel();
    _blocksByMemo.clear();
    _tagsByMemo.clear();
    _tagNoteCounts.clear();
    _activeTag = null;
    await _db.wipeNotes();
    // The stream emits the empty list right after the wipe; clearing it here
    // keeps the screen from showing the old notes for a frame.
    _memos = [];
    _updateWidgetData();
    notifyListeners();
    return count;
  }

  /// Wipes every note, block and tombstone from this device.
  ///
  /// The remote copies are not touched: this is the local half of the
  /// "delete all application data" action (the caller also clears the sync
  /// configuration, the settings and the caches).
  Future<void> wipeAllData() async {
    // Detach the backend first so no scheduled sync writes to a device that is
    // being emptied.
    useStorage(null);
    _syncDebounce?.cancel();
    _blocksByMemo.clear();
    _tagsByMemo.clear();
    _tagNoteCounts.clear();
    _activeTag = null;
    _tagConfigDirty = false;
    await _db.wipeAllData();
    _memos = [];
    _sortMode = HomeSortMode.updated;
    _sortAscending = false;
    _updateWidgetData();
    notifyListeners();
  }

  Future<void> deleteMultiple(List<String> uuids) async {
    await softDeleteMultiple(uuids);
  }

  Future<void> deleteMemo(String memoUuid) async {
    await softDeleteMultiple([memoUuid]);
  }

  /// Rejects an empty note: permanently removes it from the database
  /// and shows feedback to the user. Used when a new note is created
  /// but left completely empty (no title, content, or attachments).
  Future<void> rejectEmptyMemo(String memoUuid) async {
    try {
      await deleteMultiplePermanent([memoUuid]);
    } catch (_) {
      // Memo may not be in _memos yet (stream not delivered); delete directly
      await _db.deleteMemoCascading(memoUuid);
    }
    _scheduleSync();
  }

  /// Disables sync: marks all notes as not synced in all states (Drift,
  /// memory) and forgets the remote bookkeeping.
  ///
  /// Called when sync is turned off and when the user switches to a different
  /// backend. The new backend has no copies yet (or may have stale ones), so
  /// every note must be uploaded again. `remoteUpdatedAt` and `remoteRevision`
  /// describe the previous backend and must never be compared with the new
  /// one: clearing them makes the next sync treat the remote state as unknown
  /// and let the local library win.
  Future<void> disableSync() async {
    await _db.transaction(() async {
      await _db.customStatement(
        'UPDATE memos SET is_synced = 0, remote_file_id = NULL, '
        'remote_updated_at = NULL, remote_revision = NULL',
      );
      // The tombstones belong to the previous backend/folder as well: clearing
      // the "published" flag makes the next cycle write them to the new
      // destination, encrypted when the new backend encrypts. Without this a
      // tombstone published by a backend configured without a passphrase stays
      // in plain text inside an encrypted folder.
      await _db.customStatement('UPDATE sync_tombstones SET is_uploaded = 0');
      // The image files belong to the previous destination as well: the new
      // backend or folder has no copies of them.
      await _db.customStatement('UPDATE attachment_sync SET is_uploaded = 0');
    });
    // Reload memo list from DB to ensure we have the latest data
    _memos = await _db.watchAllMemos().first;
    debugPrint('[MemoProvider] disableSync(): all notes marked as not synced');
  }

  Future<void> changeColorMultiple(List<String> uuids, int colorIndex) async {
    for (final id in uuids) {
      // Selecting a color also clears any selected background image, matching
      // the editor: the color becomes visible and the image is removed.
      await _db.updateMemoState(
        id,
        MemosCompanion(
          colorIndex: Value(colorIndex),
          bgImageIndex: const Value(-1),
        ),
      );
    }
    _scheduleSync();
  }

  /// Applies a background image (asset index) to several notes at once.
  /// Mirrors [changeColorMultiple] for the background-image palette.
  Future<void> changeBgImageMultiple(
    List<String> uuids,
    int bgImageIndex,
  ) async {
    for (final id in uuids) {
      await _db.updateMemoState(
        id,
        MemosCompanion(bgImageIndex: Value(bgImageIndex)),
      );
    }
    _scheduleSync();
  }

  /// Pins or unpins several notes. Pinning is synced across devices, so the
  /// note is marked as not synced and its [Memo.updatedAt] is refreshed.
  Future<void> setPinnedMultiple(List<String> uuids, bool pinned) async {
    for (final id in uuids) {
      await _db.updateMemoState(id, MemosCompanion(isPinned: Value(pinned)));
    }
    _scheduleSync();
  }

  // -------------------------------------------------------------------------
  // Local backup (.kmbak)
  // -------------------------------------------------------------------------

  /// Builds a `.kmbak` with every note: active, archived and in the trash.
  ///
  /// The file is written by [BackupService]; this method only gathers the
  /// data. Images are read from the attachments folder, and a missing file is
  /// left out instead of failing the whole backup.
  Future<Uint8List> buildBackupFile({
    required bool includeImages,
    String? passphrase,
  }) async {
    final memos = await _db.select(_db.memos).get();
    final blocks = await _db.getAllBlocks();
    final links = await _db.select(_db.memoTags).get();
    final tags = await _db.allTags();

    final blocksByMemo = <String, List<Block>>{};
    for (final block in blocks) {
      (blocksByMemo[block.memoUuid] ??= <Block>[]).add(block);
    }
    final tagsByMemo = <String, List<String>>{};
    for (final link in links) {
      (tagsByMemo[link.memoUuid] ??= <String>[]).add(link.tagId);
    }

    final notes = <RemoteMemo>[
      for (final memo in memos)
        RemoteMemo(
          memo: memo,
          blocks: blocksByMemo[memo.uuid] ?? const <Block>[],
          tags: tagsByMemo[memo.uuid] ?? const <String>[],
          deletedAt: memo.deletedAt,
        ),
    ];

    final images = <String, Uint8List>{};
    if (includeImages) {
      final service = _attachmentServiceFactory();
      for (final memo in memos) {
        for (final path in attachmentPathsFromJson(memo.imageAttachments)) {
          if (path.isEmpty || images.containsKey(path)) continue;
          try {
            images[path] = await service.readStored(path);
          } catch (_) {
            // The note keeps the path; the copy simply lacks that file.
          }
        }
      }
    }

    final cleaned = passphrase?.trim() ?? '';
    return BackupService.build(
      notes: notes,
      tags: tags,
      images: images,
      passphrase: cleaned.isEmpty ? null : passphrase,
    );
  }

  /// Writes a decoded `.kmbak` into the database.
  ///
  /// [replace] deletes the notes on this device first. The tombstones stay
  /// either way: they are what stops an old remote copy of a deleted note from
  /// coming back on the next sync. A note whose uuid already exists (merge
  /// mode, or a file that repeats a uuid) is stored as a new note with a
  /// localized "(Imported)" suffix, so nothing is overwritten.
  Future<BackupImportSummary> importBackup(
    BackupData data, {
    required bool replace,
  }) async {
    final suffix = await _localizedSuffix(_importedSuffixes);
    final now = DateTime.now().toUtc();

    // Tags first: the notes reference them by uuid.
    final localTags = await _db.allTags();
    final byKey = <String, Tag>{for (final tag in localTags) tag.key: tag};
    final localIds = <String>{for (final tag in localTags) tag.id};
    final idMap = <String, String>{};
    var tagsAdded = 0;
    for (final tag in data.tags) {
      if (tag.deletedAt != null) continue;
      final local = byKey[tag.key];
      if (local != null) {
        idMap[tag.id] = local.id;
        continue;
      }
      var id = tag.id;
      if (localIds.contains(id)) {
        id = _uuid.v4();
      }
      try {
        await _db.insertTag(
          id: id,
          name: tag.name,
          key: tag.key,
          color: tag.color,
          createdAt: tag.createdAt,
          changedAt: tag.changedAt,
        );
      } catch (_) {
        // A key that slipped between the check and the insert: keep the notes,
        // they simply lose this tag.
        continue;
      }
      localIds.add(id);
      idMap[tag.id] = id;
      tagsAdded++;
    }

    if (replace) {
      // Notes and their blocks only. Attachments are swept by the usual
      // cleanup, and the tombstones must stay.
      await _db.transaction(() async {
        await _db.delete(_db.blocks).go();
        await _db.delete(_db.memos).go();
      });
      _memos = [];
    }

    final usedUuids = <String>{
      for (final memo in await _db.select(_db.memos).get()) memo.uuid,
    };
    var sortIndex = nextTopSortIndex();
    var imported = 0;
    var copies = 0;

    for (final note in data.notes) {
      final collision = usedUuids.contains(note.memo.uuid);
      final uuid = collision ? _uuid.v4() : note.memo.uuid;
      usedUuids.add(uuid);

      final blockIds = <String, String>{
        for (final block in note.blocks) block.uuid: _uuid.v4(),
      };
      final memo = note.memo.copyWith(
        uuid: uuid,
        title: collision
            ? _suffixedTitle(note.memo.title, suffix)
            : note.memo.title,
        updatedAt: note.memo.updatedAt,
        isSynced: false,
        isPinned: collision ? false : note.memo.isPinned,
        sortIndex: sortIndex--,
        deletedAt: note.memo.isDeleted ? Value(now) : const Value(null),
        remoteFileId: const Value(null),
        remoteUpdatedAt: const Value(null),
        remoteRevision: const Value(null),
        remoteExtras: Value(
          collision
              ? remapBlockExtras(note.memo.remoteExtras, blockIds)
              : note.memo.remoteExtras,
        ),
      );
      final blocks = <Block>[
        for (final block in note.blocks)
          Block(
            id: 0,
            uuid: collision ? blockIds[block.uuid]! : block.uuid,
            memoUuid: uuid,
            type: block.type,
            content: block.content,
            sortOrder: block.sortOrder,
            isDeleted: block.isDeleted,
          ),
      ];
      await _db.saveMemoWithBlocks(
        memo,
        blocks,
        replaceBlocks: true,
        writeSyncBookkeeping: true,
      );

      final tagIds = <String>{
        for (final id in note.tags)
          if (idMap[id] != null && localIds.contains(idMap[id])) idMap[id]!,
      };
      await _db.setMemoTags(uuid, tagIds);

      imported++;
      if (collision) copies++;
    }

    var imagesWritten = 0;
    if (data.images.isNotEmpty) {
      final service = _attachmentServiceFactory();
      for (final entry in data.images.entries) {
        try {
          await service.storeDownloaded(
            relativePath: entry.key,
            bytes: entry.value,
          );
          imagesWritten++;
        } catch (_) {
          // The note keeps the reference and shows the missing-image marker.
        }
      }
    }

    // The imported files have no attachment_sync rows yet; the backfill adds
    // them, so the next cycle uploads them like any other image.
    await _db.backfillAttachmentRows();
    _memos = await _db.watchAllMemos().first;
    await _refreshTagsCache();
    await refreshWidget();
    _scheduleSync();
    notifyListeners();

    return BackupImportSummary(
      notes: imported,
      copies: copies,
      images: imagesWritten,
      tags: tagsAdded,
    );
  }

  String _suffixedTitle(String title, String suffix) {
    final trimmed = title.trim();
    return trimmed.isEmpty ? suffix : '$trimmed $suffix';
  }

  /// Suffix used when duplicating a note or when saving a conflict copy,
  /// localized by the saved language preference (the provider has no context).
  static const Map<String, String> _importedSuffixes = {
    'pt': '(Importada)',
    'en': '(Imported)',
    'fr': '(Importée)',
    'de': '(Importierte)',
    'it': '(Importata)',
    'es': '(Importada)',
  };

  static const Map<String, String> _copySuffixes = {
    'pt': '(Cópia)',
    'en': '(Copy)',
    'fr': '(Copie)',
    'de': '(Kopie)',
    'it': '(Copia)',
    'es': '(Copia)',
  };

  static const Map<String, String> _conflictSuffixes = {
    'pt': '(Conflito)',
    'en': '(Conflict)',
    'fr': '(Conflit)',
    'de': '(Konflikt)',
    'it': '(Conflitto)',
    'es': '(Conflicto)',
  };

  Future<String> _localizedSuffix(Map<String, String> suffixes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString('language_code');
      if (code != null && code.isNotEmpty) {
        return suffixes[code] ?? suffixes['en']!;
      }
    } catch (_) {
      // Fall through to the system language.
    }
    // No language was chosen, so the app follows the system language: the
    // suffix must follow it too. It used to fall back to English, which gave a
    // Portuguese screen notes titled "(Conflict)".
    final system = WidgetsBinding.instance.platformDispatcher.locale;
    return suffixes[system.languageCode] ?? suffixes['en']!;
  }

  Future<String> _localizedCopySuffix() => _localizedSuffix(_copySuffixes);

  Future<String> _localizedConflictSuffix() =>
      _localizedSuffix(_conflictSuffixes);

  Future<void> duplicateMultiple(List<String> uuids) async {
    final now = DateTime.now().toUtc();
    final copySuffix = await _localizedCopySuffix();
    final List<Memo> targets = [];
    var nextSortIndex = nextTopSortIndex();

    for (var id in uuids) {
      final match = _memos.cast<Memo?>().firstWhere(
        (m) => m?.uuid == id,
        orElse: () => null,
      );
      if (match != null) {
        targets.add(match);
      }
    }

    for (var memo in targets) {
      final blocks = await _db.getBlocksForMemo(memo.uuid);
      final newUuid = _uuid.v4();
      final blockIds = <String, String>{
        for (final b in blocks) b.uuid: _uuid.v4(),
      };

      final duplicatedMemo = memo.copyWith(
        uuid: newUuid,
        title: memo.title.isNotEmpty ? '${memo.title} $copySuffix' : '',
        createdAt: now,
        updatedAt: now,
        isSynced: false,
        isDeleted: false,
        deletedAt: const Value(null),
        isPinned: false,
        sortIndex: nextSortIndex--,
        // The copy is a new note: it must not inherit the remote file of the
        // original (deleting the copy would delete the original's remote
        // file) nor the sync bookkeeping.
        remoteFileId: const Value(null),
        remoteUpdatedAt: const Value(null),
        remoteRevision: const Value(null),
        // Fields and block types added by a newer kMemo travel with the copy.
        remoteExtras: Value(remapBlockExtras(memo.remoteExtras, blockIds)),
      );

      final duplicatedBlocks = blocks
          .map(
            (b) => Block(
              id: 0,
              uuid: blockIds[b.uuid]!,
              memoUuid: newUuid,
              type: b.type,
              content: b.content,
              sortOrder: b.sortOrder,
              isDeleted: b.isDeleted,
            ),
          )
          .toList();

      await _db.saveMemoWithBlocks(duplicatedMemo, duplicatedBlocks);
      await _db.copyTags(memo.uuid, newUuid);
    }
    _scheduleSync();
  }
}

/// Passphrase that worked during one sync, reused for the remaining notes so
/// the user is not asked once per encrypted note.
class _PassphraseSession {
  final String? generalPass;
  String? userPassphrase;

  _PassphraseSession(this.generalPass);
}

/// Which part of a cycle is running, for the progress card.
enum SyncPhase {
  idle,
  reading,
  publishingDeletions,
  uploading,
  downloadingImages,
  uploadingImages,
}
