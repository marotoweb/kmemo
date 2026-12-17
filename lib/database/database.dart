// lib/database/database.dart

import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../models/attachment_paths.dart';

part 'database.g.dart';

/// Returns [now] at whole-second precision, strictly later than [stored].
///
/// Drift stores DateTime as unix seconds, so two saves within the same second
/// would share a timestamp and look identical to the other device. Moving to
/// the next second keeps every change visible.
DateTime nextMemoTimestamp(DateTime? stored, DateTime now) {
  final nowSeconds = now.toUtc().millisecondsSinceEpoch ~/ 1000;
  final storedSeconds = stored == null
      ? null
      : stored.toUtc().millisecondsSinceEpoch ~/ 1000;
  final nextSeconds = storedSeconds == null || nowSeconds > storedSeconds
      ? nowSeconds
      : storedSeconds + 1;
  return DateTime.fromMillisecondsSinceEpoch(nextSeconds * 1000, isUtc: true);
}

class Memos extends Table {
  TextColumn get uuid => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  TextColumn get remoteFileId => text().nullable()();

  // Sync bookkeeping: the remote copy this device last agreed with.
  //
  // `remoteUpdatedAt` is the `memo.updatedAt` of the payload that was last
  // uploaded or downloaded, so a remote edit can be told apart from a
  // re-upload of the same content. `remoteRevision` is the remote file's
  // modified time from the last listing, which detects a remote change
  // without downloading the note. Both are local-only and never serialised.
  DateTimeColumn get remoteUpdatedAt => dateTime().nullable()();
  DateTimeColumn get remoteRevision => dateTime().nullable()();

  // Compatibility with a newer kMemo.
  //
  // `remoteSchema` is the version of the payload format the remote copy was
  // written with (null or 0 for a client that predates the marker), and
  // `remoteExtras` keeps the parts of that payload this build does not know:
  // unknown fields and unknown block types. Both are local-only and never
  // serialised as such; the extras are merged back when the note is written
  // again, so a field added by a newer version is not dropped by this one.
  IntColumn get remoteSchema => integer().nullable()();
  TextColumn get remoteExtras => text().nullable()();

  // Visual customization and local attachments
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  IntColumn get bgImageIndex => integer().withDefault(const Constant(-1))();
  TextColumn get imageAttachments => text().withDefault(const Constant('[]'))();
  TextColumn get audioAttachments => text().withDefault(const Constant('[]'))();
  TextColumn get linkAttachments => text().withDefault(const Constant('[]'))();

  /// URLs whose link preview card the user removed on this note.
  ///
  /// It travels in the note payload: removing a card is a decision about the
  /// note, not about the device that made it. The preview metadata itself
  /// stays a local cache and is never synced.
  TextColumn get removedLinkPreviews => text().nullable()();

  // Archive control and logical deletion
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// When this device learned that the note is in the trash.
  ///
  /// Local only, never part of the remote payload: each device starts its own
  /// countdown when it sees the note in the trash, and the automatic cleanup
  /// reads it to decide when the note is deleted for good. It is set when the
  /// note is moved to the trash, cleared when it is restored, and left
  /// untouched by a local edit.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  // Home ordering: pinned notes always come first; sortIndex is the manual
  // position used by the "custom order" sort mode (local to the device).
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  IntColumn get sortIndex => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {uuid};
}

enum BlockType { text, checklist }

class BlockTypeConverter extends TypeConverter<BlockType, String> {
  const BlockTypeConverter();

  @override
  BlockType fromSql(String fromDb) {
    return BlockType.values.firstWhere(
      (e) => e.name == fromDb,
      orElse: () => BlockType.text,
    );
  }

  @override
  String toSql(BlockType value) => value.name;
}

class MapConverter extends TypeConverter<Map<String, dynamic>, String> {
  const MapConverter();

  @override
  Map<String, dynamic> fromSql(String fromDb) {
    try {
      return jsonDecode(fromDb) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  @override
  String toSql(Map<String, dynamic> value) => jsonEncode(value);
}

class Blocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get uuid => text()();
  TextColumn get memoUuid =>
      text().references(Memos, #uuid, onDelete: KeyAction.cascade)();
  TextColumn get type => text().map(const BlockTypeConverter())();
  TextColumn get content =>
      text().map(const MapConverter()).withDefault(const Constant('{}'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
}

/// Notes that were permanently deleted on this device.
///
/// The remote storage is a folder of JSON files, so removing a file is an
/// invisible event for any device that still holds that note: the other device
/// sees "no remote copy", uploads its own version and the note comes back. The
/// deletion is therefore published as a tombstone payload under the same file
/// name, and this table is what keeps it published. The row outlives the note
/// (the memo is deleted), so every later sync still knows the uuid was deleted
/// on purpose and never downloads it again.
class SyncTombstones extends Table {
  TextColumn get uuid => text()();

  /// When the note was permanently deleted (UTC).
  DateTimeColumn get deletedAt => dateTime()();

  /// Remote path of the file that must carry the tombstone. Local-only.
  TextColumn get remoteFileId => text().nullable()();

  /// Remote modified time of the tombstone file after it was published. A
  /// different value means another device wrote to that path again (an old
  /// client re-uploading the note), so the tombstone is published once more.
  DateTimeColumn get remoteRevision => dateTime().nullable()();

  /// Whether the backend already accepted the tombstone.
  BoolColumn get isUploaded => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {uuid};
}

/// Attachment files this device knows about.
///
/// An image is stored as a file next to the database and as a path inside the
/// note's `imageAttachments` list, but the note payload is not enough to sync
/// it: the binary needs its own upload state. One row per attachment file, not
/// per note, because a duplicate or a conflict copy shares the same file.
///
/// There is deliberately no foreign key to [Memos]: the row has to outlive the
/// note (a permanently deleted note keeps its images until the reference
/// sweep is sure no other device still uses them), and the same id is shared by
/// several notes.
class AttachmentSync extends Table {
  /// File name without the extension, shared by every note that uses the file.
  TextColumn get attachmentId => text()();

  /// Note the file was imported for. Informational: the real references are
  /// read from every note's `imageAttachments` list.
  TextColumn get memoUuid => text()();

  /// Path relative to the app support folder, as stored in the note.
  TextColumn get relativePath => text()();

  /// Remote id of the uploaded file (a path on WebDAV, a file id on kDrive).
  /// Null until this device uploads it, and for a file it only downloaded.
  TextColumn get remoteFileId => text().nullable()();

  /// Whether the remote copy matches the current file and encryption setting.
  BoolColumn get isUploaded => boolean().withDefault(const Constant(false))();

  /// Whether the remote copy was written encrypted. A different value from the
  /// backend's current setting is what makes the file be uploaded again, the
  /// same rule the note payload follows.
  BoolColumn get isEncrypted => boolean().withDefault(const Constant(false))();

  /// First sync cycle that found no note referencing the file.
  ///
  /// The reference set is only what this device can see, so a file is not
  /// deleted at the first sighting: it waits for the configured delay, which
  /// covers a device that still holds a note using it. Cleared as soon as a
  /// note references the file again.
  DateTimeColumn get firstUnreferencedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {attachmentId};
}

/// One label the user can attach to several notes.
///
/// [id] is a uuid generated when the tag is created and never changes. The
/// notes carry that id, not the name, so renaming or recolouring a tag does
/// not touch a note. [key] is the normalised name (lower case, accents
/// removed) and is unique: two tags with the same name cannot coexist locally.
/// A deleted tag keeps its row, with [deletedAt], as a tombstone for the
/// shared config.
class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get key => text().unique()();
  IntColumn get color => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get changedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The labels of a note, one row per pair.
///
/// Both foreign keys cascade, but the database connection does not enable
/// foreign keys, so the delete paths remove the links explicitly.
class MemoTags extends Table {
  TextColumn get memoUuid => text().references(
    Memos,
    #uuid,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get tagId => text().references(
    Tags,
    #id,
    onDelete: KeyAction.cascade,
  )();

  @override
  Set<Column> get primaryKey => {memoUuid, tagId};
}

/// A tag and how many notes carry it, for the management screen.
class TagWithCount {
  final Tag tag;
  final int count;

  const TagWithCount(this.tag, this.count);
}

@DriftDatabase(
  tables: [Memos, Blocks, SyncTombstones, AttachmentSync, Tags, MemoTags],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Database backed by the given executor, used by tests (for example an
  /// in-memory `NativeDatabase.memory()`).
  AppDatabase.forTesting(super.e);

  @override
  // v6 adds the remote sync bookkeeping columns; v7 adds the tombstones that
  // make a permanent deletion propagate to the other devices; v8 adds the
  // attachment rows that let the image files sync and be swept; v9 adds the
  // payload schema and the unknown parts of the remote payload, so a note
  // written by a newer kMemo keeps what this build cannot read; v10 adds the
  // removed link previews, which now travel with the note; v11 adds the moment
  // a note entered the trash, which drives the automatic cleanup; v12 adds
  // tags and the links between tags and notes; v13 makes the tag colour
  // optional, so a tag can exist without one.
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async => await m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(memos, memos.colorIndex);
        await m.addColumn(memos, memos.bgImageIndex);
        await m.addColumn(memos, memos.imageAttachments);
        await m.addColumn(memos, memos.audioAttachments);
        await m.addColumn(memos, memos.linkAttachments);
      }
      if (from < 3) {
        await m.addColumn(memos, memos.isArchived);
      }
      if (from < 4) {
        await m.addColumn(memos, memos.isDeleted);
      }
      if (from < 5) {
        await m.addColumn(memos, memos.isPinned);
        await m.addColumn(memos, memos.sortIndex);
      }
      if (from < 7) {
        await m.createTable(syncTombstones);
      }
      if (from < 8) {
        await m.createTable(attachmentSync);
      }
      if (from < 9) {
        await m.addColumn(memos, memos.remoteSchema);
        await m.addColumn(memos, memos.remoteExtras);
      }
      if (from < 10) {
        await m.addColumn(memos, memos.removedLinkPreviews);
      }
      if (from < 11) {
        await m.addColumn(memos, memos.deletedAt);
        // The notes already in the trash start their countdown now. Seeding it
        // from their last edit would delete on the first start after the
        // upgrade notes the user had never been warned about.
        final seconds = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
        await customStatement(
          'UPDATE memos SET deleted_at = ? WHERE is_deleted = 1',
          [seconds],
        );
      }
      if (from < 12) {
        await m.createTable(tags);
        await m.createTable(memoTags);
      }
      if (from < 13) {
        // The colour column goes from NOT NULL to nullable.
        await m.alterTable(TableMigration(tags));
      }
      if (from < 6) {
        await m.addColumn(memos, memos.remoteUpdatedAt);
        await m.addColumn(memos, memos.remoteRevision);
        // A note already marked as synced matches the remote copy it was
        // uploaded with, so seed its remote timestamp from the local one.
        // This keeps a remote edit detectable after the upgrade. The revision
        // stays unknown and is adopted from the next listing without
        // downloading the note.
        await customStatement(
          'UPDATE memos SET remote_updated_at = updated_at WHERE is_synced = 1',
        );
      }
    },
  );

  // -------------------------------------------------------------------------
  // Tags
  // -------------------------------------------------------------------------

  /// Every visible tag with the number of notes that carry it, by name.
  Future<List<TagWithCount>> getAllTagsWithCounts() async {
    // Count in Dart: the link table is small, and a grouped outer join on
    // `selectOnly` returned no rows on the device.
    final links = await select(memoTags).get();
    final counts = <String, int>{};
    for (final link in links) {
      counts[link.tagId] = (counts[link.tagId] ?? 0) + 1;
    }
    final visible = (await allTags())
        .where((tag) => tag.deletedAt == null)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return [
      for (final tag in visible) TagWithCount(tag, counts[tag.id] ?? 0),
    ];
  }

  /// Every tag, including the deleted ones, for the shared config.
  Future<List<Tag>> allTags() => select(tags).get();

  /// The tag whose normalised key is [key], deleted or not.
  Future<Tag?> tagByKey(String key) =>
      (select(tags)..where((t) => t.key.equals(key))).getSingleOrNull();

  Future<Tag?> tagById(String id) =>
      (select(tags)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertTag({
    required String id,
    required String name,
    required String key,
    required DateTime createdAt,
    required DateTime changedAt,
    int? color,
    DateTime? deletedAt,
  }) {
    return into(tags).insert(
      TagsCompanion.insert(
        id: id,
        name: name,
        key: key,
        createdAt: createdAt,
        changedAt: changedAt,
        color: Value(color),
        deletedAt: Value(deletedAt),
      ),
    );
  }

  Future<void> updateTag(
    String id, {
    String? name,
    String? key,
    int? color,
    bool clearColor = false,
    DateTime? changedAt,
    DateTime? deletedAt,
  }) {
    return (update(tags)..where((t) => t.id.equals(id))).write(
      TagsCompanion(
        name: name == null ? const Value.absent() : Value(name),
        key: key == null ? const Value.absent() : Value(key),
        color: clearColor
            ? const Value(null)
            : (color == null ? const Value.absent() : Value(color)),
        changedAt: changedAt == null ? const Value.absent() : Value(changedAt),
        deletedAt: deletedAt == null
            ? const Value.absent()
            : Value(deletedAt),
      ),
    );
  }

  /// Brings a deleted tag back, for a create with a name that still has a
  /// tombstone. The caller supplies the new colour and the new timestamp.
  Future<void> reviveTag(
    String id, {
    required String name,
    required String key,
    required DateTime changedAt,
    int? color,
    bool clearColor = false,
  }) {
    return (update(tags)..where((t) => t.id.equals(id))).write(
      TagsCompanion(
        name: Value(name),
        key: Value(key),
        changedAt: Value(changedAt),
        deletedAt: const Value(null),
        color: clearColor
            ? const Value(null)
            : (color == null ? const Value.absent() : Value(color)),
      ),
    );
  }

  /// Deletes a tag row and its links for good, used when a duplicate is
  /// replaced by the canonical tag from the shared config.
  Future<void> hardDeleteTag(String id) async {
    await transaction(() async {
      await (delete(memoTags)..where((t) => t.tagId.equals(id))).go();
      await (delete(tags)..where((t) => t.id.equals(id))).go();
    });
  }

  /// Marks a tag as deleted without dropping its row: the shared config needs
  /// the tombstone so an offline note cannot bring it back.
  Future<void> markTagDeleted(String id, DateTime deletedAt) async {
    await (delete(memoTags)..where((t) => t.tagId.equals(id))).go();
    await updateTag(id, deletedAt: deletedAt, changedAt: deletedAt);
  }

  /// The tags of one note, sorted by name. Deleted tags are hidden.
  Future<List<Tag>> tagsForMemo(String uuid) async {
    final query = select(tags).join([
      innerJoin(memoTags, memoTags.tagId.equalsExp(tags.id)),
    ])..where(memoTags.memoUuid.equals(uuid) & tags.deletedAt.isNull());
    query.orderBy([OrderingTerm.asc(tags.name)]);
    return (await query.get()).map((row) => row.readTable(tags)).toList();
  }

  /// The tags of every note, keyed by note uuid, for the home list.
  Future<Map<String, List<Tag>>> tagsByMemo() async {
    final query = select(memoTags).join([
      innerJoin(tags, tags.id.equalsExp(memoTags.tagId)),
    ])..where(tags.deletedAt.isNull());
    query.orderBy([OrderingTerm.asc(tags.name)]);
    final result = <String, List<Tag>>{};
    for (final row in await query.get()) {
      final link = row.readTable(memoTags);
      result.putIfAbsent(link.memoUuid, () => []).add(row.readTable(tags));
    }
    return result;
  }

  Future<void> setMemoTags(String uuid, Iterable<String> tagIds) async {
    final ids = tagIds.toSet();
    await transaction(() async {
      await (delete(memoTags)..where((t) => t.memoUuid.equals(uuid))).go();
      if (ids.isEmpty) return;
      await batch(
        (b) => b.insertAll(
          memoTags,
          [
            for (final id in ids)
              MemoTagsCompanion.insert(memoUuid: uuid, tagId: id),
          ],
          mode: InsertMode.insertOrIgnore,
        ),
      );
    });
  }

  /// The notes that carry a tag, for the adoption and merge touches.
  Future<List<String>> memoUuidsWithTag(String tagId) async {
    final query = select(memoTags)..where((t) => t.tagId.equals(tagId));
    return (await query.get()).map((row) => row.memoUuid).toList();
  }

  /// The notes that carry every tag in [tagIds] (AND), for the home filter.
  Future<Set<String>> memoUuidsWithAllTags(List<String> tagIds) async {
    if (tagIds.isEmpty) return {};
    final query = select(memoTags)..where((t) => t.tagId.isIn(tagIds));
    final byMemo = <String, Set<String>>{};
    for (final row in await query.get()) {
      byMemo.putIfAbsent(row.memoUuid, () => {}).add(row.tagId);
    }
    return {
      for (final entry in byMemo.entries)
        if (entry.value.containsAll(tagIds)) entry.key,
    };
  }

  /// Copies the tag links of [fromUuid] to [toUuid], for a duplicate or a
  /// conflict copy. Links that already exist are left alone.
  Future<void> copyTags(String fromUuid, String toUuid) async {
    final links = await (select(
      memoTags,
    )..where((t) => t.memoUuid.equals(fromUuid))).get();
    if (links.isEmpty) return;
    await batch(
      (b) => b.insertAll(
        memoTags,
        [
          for (final link in links)
            MemoTagsCompanion.insert(memoUuid: toUuid, tagId: link.tagId),
        ],
        mode: InsertMode.insertOrIgnore,
      ),
    );
  }

  /// Moves every link of [fromId] to [toId], for an adopted duplicate. Returns
  /// the notes that changed, so the caller can mark them for sync.
  Future<List<String>> remapTagLinks(String fromId, String toId) async {
    final uuids = await memoUuidsWithTag(fromId);
    if (uuids.isEmpty) return const [];
    await batch(
      (b) => b.insertAll(
        memoTags,
        [
          for (final uuid in uuids)
            MemoTagsCompanion.insert(memoUuid: uuid, tagId: toId),
        ],
        mode: InsertMode.insertOrIgnore,
      ),
    );
    await (delete(memoTags)..where((t) => t.tagId.equals(fromId))).go();
    return uuids;
  }

  /// Marks every note that carries [tagId] as changed. Used when the note
  /// payload changes because a tag id was adopted or merged, never for a
  /// rename or a colour change.
  Future<void> touchMemosWithTag(String tagId) async {
    final uuids = await memoUuidsWithTag(tagId);
    for (final uuid in uuids) {
      await updateMemoState(uuid, const MemosCompanion());
    }
  }

  // Listing with descending order
  Stream<List<Memo>> watchAllMemos() {
    return (select(memos)..orderBy([
          (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Future<List<Block>> getBlocksForMemo(String memoUuid) {
    return (select(blocks)
          ..where(
            (t) => t.memoUuid.equals(memoUuid) & t.isDeleted.equals(false),
          )
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
  }

  /// Loads every non-deleted block in one query. Used to warm the preview
  /// cache so the home cards never query SQLite while scrolling.
  Future<List<Block>> getAllBlocks() {
    return (select(blocks)
          ..where((t) => t.isDeleted.equals(false))
          ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
        .get();
  }

  /// Saves a note and its blocks.
  ///
  /// [replaceBlocks] must be set when [memoBlocks] comes from a remote payload:
  /// those blocks carry their uuid but no local id, and the primary key is the
  /// autoincrement `id`, so inserting them next to the stored rows duplicates
  /// every block (the note text appeared twice after a download). The payload
  /// is the whole note, so the stored block set is replaced instead.
  /// [writeSyncBookkeeping] must be true only when the caller is the sync
  /// itself (a download, or a note written from a remote payload). A local edit
  /// owns the note's content, never the remote bookkeeping: writing the whole
  /// row rolled `remoteFileId`, `remoteUpdatedAt` and `remoteRevision` back to
  /// the snapshot the editor had loaded. When a sync cycle finished the upload
  /// in between, it had just recorded the timestamp of the file it wrote, and
  /// the editor's write restored an older one. The next cycle then compared the
  /// remote payload with that older timestamp, saw both sides as changed and
  /// saved a conflict copy of our own upload. Editing a checklist, which saves
  /// on every tap, produced several copies in a row.
  Future<void> saveMemoWithBlocks(
    Memo memo,
    List<Block> memoBlocks, {
    bool replaceBlocks = false,
    bool writeSyncBookkeeping = false,
  }) async {
    await transaction(() async {
      if (writeSyncBookkeeping) {
        // `deletedAt` is local, so a payload never carries it. A note that
        // arrives flagged as deleted starts its countdown here; one already
        // stored keeps the moment it entered this device's trash.
        var row = memo;
        if (memo.isDeleted) {
          final stored =
              await (select(memos)
                    ..where((t) => t.uuid.equals(memo.uuid)))
                  .getSingleOrNull();
          row = memo.copyWith(
            deletedAt: Value(stored?.deletedAt ?? DateTime.now().toUtc()),
          );
        }
        await into(memos).insert(row, mode: InsertMode.insertOrReplace);
      } else {
        await saveMemoRow(memo);
      }
      if (replaceBlocks) {
        await (delete(blocks)..where((t) => t.memoUuid.equals(memo.uuid))).go();
      }
      for (var block in memoBlocks) {
        if (block.id == 0) {
          await into(blocks).insert(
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
        } else {
          await into(blocks).insert(block, mode: InsertMode.insertOrReplace);
        }
      }
    });
  }

  /// Writes the columns a local edit owns, leaving the remote bookkeeping
  /// (`remoteFileId`, `remoteUpdatedAt`, `remoteRevision`) exactly as stored.
  ///
  /// A row is updated when it exists; only a note that is not stored yet is
  /// inserted whole.
  Future<void> saveMemoRow(Memo memo) async {
    final updated =
        await (update(memos)..where((t) => t.uuid.equals(memo.uuid))).write(
          MemosCompanion(
            title: Value(memo.title),
            createdAt: Value(memo.createdAt),
            updatedAt: Value(memo.updatedAt),
            isSynced: Value(memo.isSynced),
            colorIndex: Value(memo.colorIndex),
            bgImageIndex: Value(memo.bgImageIndex),
            imageAttachments: Value(memo.imageAttachments),
            audioAttachments: Value(memo.audioAttachments),
            linkAttachments: Value(memo.linkAttachments),
            isArchived: Value(memo.isArchived),
            isDeleted: Value(memo.isDeleted),
            isPinned: Value(memo.isPinned),
            sortIndex: Value(memo.sortIndex),
          ),
        );
    if (updated == 0) {
      await into(memos).insert(memo, mode: InsertMode.insertOrReplace);
    }
  }

  /// Applies a change to a synced field of a note.
  ///
  /// [changes] carries the columns the action owns; this method adds
  /// `is_synced = 0` and a timestamp **strictly later** than the stored one.
  /// Drift stores the timestamp in seconds and the merge compares it at second
  /// precision, so a flag changed in the same second as the previous update
  /// would look unchanged to the other device. Moving to the next second keeps
  /// every change visible, and doing it against the stored value (not a stale
  /// in-memory copy) also makes the action work for a note the provider has
  /// not loaded yet.
  Future<void> updateMemoState(String memoUuid, MemosCompanion changes) async {
    await transaction(() async {
      final row = await (select(
        memos,
      )..where((t) => t.uuid.equals(memoUuid))).getSingleOrNull();
      if (row == null) return;
      final next = nextMemoTimestamp(row.updatedAt, DateTime.now().toUtc());
      await (update(memos)..where((t) => t.uuid.equals(memoUuid))).write(
        changes.copyWith(isSynced: const Value(false), updatedAt: Value(next)),
      );
    });
  }

  /// Archives or unarchives a note.
  ///
  /// The archive flag is part of the remote payload, so the note is marked as
  /// not synced and `updatedAt` is refreshed (see [updateMemoState]).
  Future<void> updateMemoArchiveStatus(String memoUuid, bool archived) {
    return updateMemoState(
      memoUuid,
      MemosCompanion(isArchived: Value(archived)),
    );
  }

  /// Stores the link previews the user removed on [memoUuid].
  Future<void> updateMemoRemovedLinkPreviews(String memoUuid, String json) {
    return updateMemoState(
      memoUuid,
      MemosCompanion(removedLinkPreviews: Value(json)),
    );
  }

  Future<void> deleteMemoCascading(String memoUuid) async {
    await transaction(() async {
      await (delete(memoTags)..where((t) => t.memoUuid.equals(memoUuid))).go();
      await (delete(blocks)..where((t) => t.memoUuid.equals(memoUuid))).go();
      await (delete(memos)..where((t) => t.uuid.equals(memoUuid))).go();
    });
  }

  /// Removes every note and block from this device.
  ///
  /// Tombstones are kept: they describe deletions this device still has to
  /// publish, and they are not notes. The remote copies are not touched.
  ///
  /// Attachment rows go with the notes: the action also empties the attachments
  /// folder, so a row would point at a file that no longer exists.
  Future<void> wipeNotes() async {
    await transaction(() async {
      await delete(attachmentSync).go();
      await delete(memoTags).go();
      await delete(blocks).go();
      await delete(memos).go();
    });
  }

  /// Removes every note, block and tombstone from this device.
  ///
  /// Used by the "delete all application data" action. The remote copies are
  /// deliberately not touched: the action clears this device, and the user is
  /// told that notes already synced stay on the server.
  Future<void> wipeAllData() async {
    await transaction(() async {
      await delete(attachmentSync).go();
      await delete(syncTombstones).go();
      await delete(memoTags).go();
      await delete(tags).go();
      await delete(blocks).go();
      await delete(memos).go();
    });
  }

  /// Every permanent deletion this device still has to publish.
  Future<List<SyncTombstone>> getTombstones() => select(syncTombstones).get();

  /// Records that [uuid] was permanently deleted, replacing any previous row.
  Future<void> recordTombstone({
    required String uuid,
    required DateTime deletedAt,
    String? remoteFileId,
    DateTime? remoteRevision,
    bool isUploaded = false,
  }) {
    return into(syncTombstones).insertOnConflictUpdate(
      SyncTombstonesCompanion.insert(
        uuid: uuid,
        deletedAt: deletedAt,
        remoteFileId: Value(remoteFileId),
        remoteRevision: Value(remoteRevision),
        isUploaded: Value(isUploaded),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Attachments
  // ---------------------------------------------------------------------

  /// Every attachment row, read by the sync and by the reference sweep.
  Future<List<AttachmentSyncData>> getAttachmentRows() =>
      select(attachmentSync).get();

  /// Inserts a row for an attachment that is not known yet.
  ///
  /// Called at startup for every path the notes already store, so an image
  /// imported before this table existed is uploaded once instead of looking
  /// like an orphan to the sweep.
  Future<void> insertAttachmentRowIfMissing({
    required String attachmentId,
    required String memoUuid,
    required String relativePath,
  }) {
    return into(attachmentSync).insert(
      AttachmentSyncCompanion.insert(
        attachmentId: attachmentId,
        memoUuid: memoUuid,
        relativePath: relativePath,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  /// Records that the remote copy now matches the local file.
  ///
  /// [remoteFileId] is left untouched when it is null, which is the case for a
  /// file this device only downloaded.
  Future<void> markAttachmentUploaded(
    String attachmentId, {
    String? remoteFileId,
    required bool encrypted,
  }) async {
    await (update(
      attachmentSync,
    )..where((t) => t.attachmentId.equals(attachmentId))).write(
      AttachmentSyncCompanion(
        isUploaded: const Value(true),
        isEncrypted: Value(encrypted),
        remoteFileId: remoteFileId == null
            ? const Value.absent()
            : Value(remoteFileId),
      ),
    );
  }

  /// Marks one attachment as not uploaded, so the next pass writes it again.
  ///
  /// Used when the server no longer holds the file although this device
  /// recorded it as published: another device removed it (the sweep), and the
  /// note that still references it would otherwise point at nothing.
  Future<void> markAttachmentForUpload(String attachmentId) async {
    await (update(attachmentSync)
          ..where((t) => t.attachmentId.equals(attachmentId)))
        .write(const AttachmentSyncCompanion(isUploaded: Value(false)));
  }

  /// Marks every attachment as not uploaded, so the next cycle writes them all
  /// to the current backend with its current encryption setting.
  Future<void> markAllAttachmentsForUpload() async {
    await update(
      attachmentSync,
    ).write(const AttachmentSyncCompanion(isUploaded: Value(false)));
  }

  /// Marks as not uploaded the attachments whose remote copy was written with a
  /// different encryption setting from [encrypted].
  ///
  /// Same rule as the note payload: enabling the passphrase must replace the
  /// plain-text copies on the server, and disabling it rewrites them plain.
  Future<void> markAttachmentsWithDifferentEncryption(bool encrypted) async {
    await (update(attachmentSync)
          ..where((t) => t.isEncrypted.equals(!encrypted)))
        .write(const AttachmentSyncCompanion(isUploaded: Value(false)));
  }

  /// Sets or clears the first sync cycle that found no note using the file.
  Future<void> setAttachmentUnreferencedAt(
    String attachmentId,
    DateTime? value,
  ) async {
    await (update(attachmentSync)
          ..where((t) => t.attachmentId.equals(attachmentId)))
        .write(AttachmentSyncCompanion(firstUnreferencedAt: Value(value)));
  }

  Future<void> deleteAttachmentRow(String attachmentId) async {
    await (delete(
      attachmentSync,
    )..where((t) => t.attachmentId.equals(attachmentId))).go();
  }

  /// Creates the missing attachment rows from the paths the notes already store.
  ///
  /// Idempotent: it only inserts what is not known yet, so it is safe to run on
  /// every start.
  Future<void> backfillAttachmentRows() async {
    final known = (await select(
      attachmentSync,
    ).get()).map((row) => row.attachmentId).toSet();
    final withImages = await (select(
      memos,
    )..where((t) => t.imageAttachments.equals('[]').not())).get();
    for (final memo in withImages) {
      for (final path in attachmentPathsFromJson(memo.imageAttachments)) {
        final id = attachmentIdFromPath(path);
        if (id.isEmpty || !known.add(id)) continue;
        await insertAttachmentRowIfMissing(
          attachmentId: id,
          memoUuid: memo.uuid,
          relativePath: path,
        );
      }
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    // On the desktop the documents folder is the user's home directory
    // ($XDG_DOCUMENTS_DIR is usually unset on Linux), which would leave a
    // kmemo.sqlite next to their files. The app support folder
    // ($XDG_DATA_HOME) is the right place there.
    //
    // Android keeps the documents folder: it is already app-private storage,
    // so changing it would move every existing note.
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      final support = await getApplicationSupportDirectory();
      final file = File(p.join(support.path, 'kmemo.sqlite'));
      if (!await file.exists()) {
        // One-time move from the older location.
        final legacy = File(
          p.join(
            (await getApplicationDocumentsDirectory()).path,
            'kmemo.sqlite',
          ),
        );
        if (await legacy.exists()) {
          await support.create(recursive: true);
          await legacy.copy(file.path);
          // Keep the old file under a name the app will not open again: a
          // silent copy left behind would look like live data after a rollback.
          try {
            await legacy.rename('${legacy.path}.migrated');
          } catch (_) {
            // A read-only home is not worth failing the start for.
          }
        }
      }
      return NativeDatabase(file);
    }

    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'kmemo.sqlite'));
    return NativeDatabase(file);
  });
}
