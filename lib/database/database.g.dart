// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $MemosTable extends Memos with TableInfo<$MemosTable, Memo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _remoteFileIdMeta = const VerificationMeta(
    'remoteFileId',
  );
  @override
  late final GeneratedColumn<String> remoteFileId = GeneratedColumn<String>(
    'remote_file_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteUpdatedAtMeta = const VerificationMeta(
    'remoteUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> remoteUpdatedAt =
      GeneratedColumn<DateTime>(
        'remote_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _remoteRevisionMeta = const VerificationMeta(
    'remoteRevision',
  );
  @override
  late final GeneratedColumn<DateTime> remoteRevision =
      GeneratedColumn<DateTime>(
        'remote_revision',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _remoteSchemaMeta = const VerificationMeta(
    'remoteSchema',
  );
  @override
  late final GeneratedColumn<int> remoteSchema = GeneratedColumn<int>(
    'remote_schema',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteExtrasMeta = const VerificationMeta(
    'remoteExtras',
  );
  @override
  late final GeneratedColumn<String> remoteExtras = GeneratedColumn<String>(
    'remote_extras',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bgImageIndexMeta = const VerificationMeta(
    'bgImageIndex',
  );
  @override
  late final GeneratedColumn<int> bgImageIndex = GeneratedColumn<int>(
    'bg_image_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(-1),
  );
  static const VerificationMeta _imageAttachmentsMeta = const VerificationMeta(
    'imageAttachments',
  );
  @override
  late final GeneratedColumn<String> imageAttachments = GeneratedColumn<String>(
    'image_attachments',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _audioAttachmentsMeta = const VerificationMeta(
    'audioAttachments',
  );
  @override
  late final GeneratedColumn<String> audioAttachments = GeneratedColumn<String>(
    'audio_attachments',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _linkAttachmentsMeta = const VerificationMeta(
    'linkAttachments',
  );
  @override
  late final GeneratedColumn<String> linkAttachments = GeneratedColumn<String>(
    'link_attachments',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _removedLinkPreviewsMeta =
      const VerificationMeta('removedLinkPreviews');
  @override
  late final GeneratedColumn<String> removedLinkPreviews =
      GeneratedColumn<String>(
        'removed_link_previews',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortIndexMeta = const VerificationMeta(
    'sortIndex',
  );
  @override
  late final GeneratedColumn<int> sortIndex = GeneratedColumn<int>(
    'sort_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    title,
    createdAt,
    updatedAt,
    isSynced,
    remoteFileId,
    remoteUpdatedAt,
    remoteRevision,
    remoteSchema,
    remoteExtras,
    colorIndex,
    bgImageIndex,
    imageAttachments,
    audioAttachments,
    linkAttachments,
    removedLinkPreviews,
    isArchived,
    isDeleted,
    deletedAt,
    isPinned,
    sortIndex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Memo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    if (data.containsKey('remote_file_id')) {
      context.handle(
        _remoteFileIdMeta,
        remoteFileId.isAcceptableOrUnknown(
          data['remote_file_id']!,
          _remoteFileIdMeta,
        ),
      );
    }
    if (data.containsKey('remote_updated_at')) {
      context.handle(
        _remoteUpdatedAtMeta,
        remoteUpdatedAt.isAcceptableOrUnknown(
          data['remote_updated_at']!,
          _remoteUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('remote_revision')) {
      context.handle(
        _remoteRevisionMeta,
        remoteRevision.isAcceptableOrUnknown(
          data['remote_revision']!,
          _remoteRevisionMeta,
        ),
      );
    }
    if (data.containsKey('remote_schema')) {
      context.handle(
        _remoteSchemaMeta,
        remoteSchema.isAcceptableOrUnknown(
          data['remote_schema']!,
          _remoteSchemaMeta,
        ),
      );
    }
    if (data.containsKey('remote_extras')) {
      context.handle(
        _remoteExtrasMeta,
        remoteExtras.isAcceptableOrUnknown(
          data['remote_extras']!,
          _remoteExtrasMeta,
        ),
      );
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    }
    if (data.containsKey('bg_image_index')) {
      context.handle(
        _bgImageIndexMeta,
        bgImageIndex.isAcceptableOrUnknown(
          data['bg_image_index']!,
          _bgImageIndexMeta,
        ),
      );
    }
    if (data.containsKey('image_attachments')) {
      context.handle(
        _imageAttachmentsMeta,
        imageAttachments.isAcceptableOrUnknown(
          data['image_attachments']!,
          _imageAttachmentsMeta,
        ),
      );
    }
    if (data.containsKey('audio_attachments')) {
      context.handle(
        _audioAttachmentsMeta,
        audioAttachments.isAcceptableOrUnknown(
          data['audio_attachments']!,
          _audioAttachmentsMeta,
        ),
      );
    }
    if (data.containsKey('link_attachments')) {
      context.handle(
        _linkAttachmentsMeta,
        linkAttachments.isAcceptableOrUnknown(
          data['link_attachments']!,
          _linkAttachmentsMeta,
        ),
      );
    }
    if (data.containsKey('removed_link_previews')) {
      context.handle(
        _removedLinkPreviewsMeta,
        removedLinkPreviews.isAcceptableOrUnknown(
          data['removed_link_previews']!,
          _removedLinkPreviewsMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('sort_index')) {
      context.handle(
        _sortIndexMeta,
        sortIndex.isAcceptableOrUnknown(data['sort_index']!, _sortIndexMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  Memo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Memo(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      isSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_synced'],
      )!,
      remoteFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_file_id'],
      ),
      remoteUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}remote_updated_at'],
      ),
      remoteRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}remote_revision'],
      ),
      remoteSchema: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_schema'],
      ),
      remoteExtras: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_extras'],
      ),
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      bgImageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bg_image_index'],
      )!,
      imageAttachments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_attachments'],
      )!,
      audioAttachments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_attachments'],
      )!,
      linkAttachments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link_attachments'],
      )!,
      removedLinkPreviews: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}removed_link_previews'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      sortIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_index'],
      )!,
    );
  }

  @override
  $MemosTable createAlias(String alias) {
    return $MemosTable(attachedDatabase, alias);
  }
}

class Memo extends DataClass implements Insertable<Memo> {
  final String uuid;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;
  final String? remoteFileId;
  final DateTime? remoteUpdatedAt;
  final DateTime? remoteRevision;
  final int? remoteSchema;
  final String? remoteExtras;
  final int colorIndex;
  final int bgImageIndex;
  final String imageAttachments;
  final String audioAttachments;
  final String linkAttachments;

  /// URLs whose link preview card the user removed on this note.
  ///
  /// It travels in the note payload: removing a card is a decision about the
  /// note, not about the device that made it. The preview metadata itself
  /// stays a local cache and is never synced.
  final String? removedLinkPreviews;
  final bool isArchived;
  final bool isDeleted;

  /// When this device learned that the note is in the trash.
  ///
  /// Local only, never part of the remote payload: each device starts its own
  /// countdown when it sees the note in the trash, and the automatic cleanup
  /// reads it to decide when the note is deleted for good. It is set when the
  /// note is moved to the trash, cleared when it is restored, and left
  /// untouched by a local edit.
  final DateTime? deletedAt;
  final bool isPinned;
  final int sortIndex;
  const Memo({
    required this.uuid,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.isSynced,
    this.remoteFileId,
    this.remoteUpdatedAt,
    this.remoteRevision,
    this.remoteSchema,
    this.remoteExtras,
    required this.colorIndex,
    required this.bgImageIndex,
    required this.imageAttachments,
    required this.audioAttachments,
    required this.linkAttachments,
    this.removedLinkPreviews,
    required this.isArchived,
    required this.isDeleted,
    this.deletedAt,
    required this.isPinned,
    required this.sortIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['title'] = Variable<String>(title);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_synced'] = Variable<bool>(isSynced);
    if (!nullToAbsent || remoteFileId != null) {
      map['remote_file_id'] = Variable<String>(remoteFileId);
    }
    if (!nullToAbsent || remoteUpdatedAt != null) {
      map['remote_updated_at'] = Variable<DateTime>(remoteUpdatedAt);
    }
    if (!nullToAbsent || remoteRevision != null) {
      map['remote_revision'] = Variable<DateTime>(remoteRevision);
    }
    if (!nullToAbsent || remoteSchema != null) {
      map['remote_schema'] = Variable<int>(remoteSchema);
    }
    if (!nullToAbsent || remoteExtras != null) {
      map['remote_extras'] = Variable<String>(remoteExtras);
    }
    map['color_index'] = Variable<int>(colorIndex);
    map['bg_image_index'] = Variable<int>(bgImageIndex);
    map['image_attachments'] = Variable<String>(imageAttachments);
    map['audio_attachments'] = Variable<String>(audioAttachments);
    map['link_attachments'] = Variable<String>(linkAttachments);
    if (!nullToAbsent || removedLinkPreviews != null) {
      map['removed_link_previews'] = Variable<String>(removedLinkPreviews);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['is_pinned'] = Variable<bool>(isPinned);
    map['sort_index'] = Variable<int>(sortIndex);
    return map;
  }

  MemosCompanion toCompanion(bool nullToAbsent) {
    return MemosCompanion(
      uuid: Value(uuid),
      title: Value(title),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      isSynced: Value(isSynced),
      remoteFileId: remoteFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteFileId),
      remoteUpdatedAt: remoteUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteUpdatedAt),
      remoteRevision: remoteRevision == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteRevision),
      remoteSchema: remoteSchema == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteSchema),
      remoteExtras: remoteExtras == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteExtras),
      colorIndex: Value(colorIndex),
      bgImageIndex: Value(bgImageIndex),
      imageAttachments: Value(imageAttachments),
      audioAttachments: Value(audioAttachments),
      linkAttachments: Value(linkAttachments),
      removedLinkPreviews: removedLinkPreviews == null && nullToAbsent
          ? const Value.absent()
          : Value(removedLinkPreviews),
      isArchived: Value(isArchived),
      isDeleted: Value(isDeleted),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      isPinned: Value(isPinned),
      sortIndex: Value(sortIndex),
    );
  }

  factory Memo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Memo(
      uuid: serializer.fromJson<String>(json['uuid']),
      title: serializer.fromJson<String>(json['title']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
      remoteFileId: serializer.fromJson<String?>(json['remoteFileId']),
      remoteUpdatedAt: serializer.fromJson<DateTime?>(json['remoteUpdatedAt']),
      remoteRevision: serializer.fromJson<DateTime?>(json['remoteRevision']),
      remoteSchema: serializer.fromJson<int?>(json['remoteSchema']),
      remoteExtras: serializer.fromJson<String?>(json['remoteExtras']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      bgImageIndex: serializer.fromJson<int>(json['bgImageIndex']),
      imageAttachments: serializer.fromJson<String>(json['imageAttachments']),
      audioAttachments: serializer.fromJson<String>(json['audioAttachments']),
      linkAttachments: serializer.fromJson<String>(json['linkAttachments']),
      removedLinkPreviews: serializer.fromJson<String?>(
        json['removedLinkPreviews'],
      ),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      sortIndex: serializer.fromJson<int>(json['sortIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'title': serializer.toJson<String>(title),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
      'remoteFileId': serializer.toJson<String?>(remoteFileId),
      'remoteUpdatedAt': serializer.toJson<DateTime?>(remoteUpdatedAt),
      'remoteRevision': serializer.toJson<DateTime?>(remoteRevision),
      'remoteSchema': serializer.toJson<int?>(remoteSchema),
      'remoteExtras': serializer.toJson<String?>(remoteExtras),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'bgImageIndex': serializer.toJson<int>(bgImageIndex),
      'imageAttachments': serializer.toJson<String>(imageAttachments),
      'audioAttachments': serializer.toJson<String>(audioAttachments),
      'linkAttachments': serializer.toJson<String>(linkAttachments),
      'removedLinkPreviews': serializer.toJson<String?>(removedLinkPreviews),
      'isArchived': serializer.toJson<bool>(isArchived),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'isPinned': serializer.toJson<bool>(isPinned),
      'sortIndex': serializer.toJson<int>(sortIndex),
    };
  }

  Memo copyWith({
    String? uuid,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
    Value<String?> remoteFileId = const Value.absent(),
    Value<DateTime?> remoteUpdatedAt = const Value.absent(),
    Value<DateTime?> remoteRevision = const Value.absent(),
    Value<int?> remoteSchema = const Value.absent(),
    Value<String?> remoteExtras = const Value.absent(),
    int? colorIndex,
    int? bgImageIndex,
    String? imageAttachments,
    String? audioAttachments,
    String? linkAttachments,
    Value<String?> removedLinkPreviews = const Value.absent(),
    bool? isArchived,
    bool? isDeleted,
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? isPinned,
    int? sortIndex,
  }) => Memo(
    uuid: uuid ?? this.uuid,
    title: title ?? this.title,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isSynced: isSynced ?? this.isSynced,
    remoteFileId: remoteFileId.present ? remoteFileId.value : this.remoteFileId,
    remoteUpdatedAt: remoteUpdatedAt.present
        ? remoteUpdatedAt.value
        : this.remoteUpdatedAt,
    remoteRevision: remoteRevision.present
        ? remoteRevision.value
        : this.remoteRevision,
    remoteSchema: remoteSchema.present ? remoteSchema.value : this.remoteSchema,
    remoteExtras: remoteExtras.present ? remoteExtras.value : this.remoteExtras,
    colorIndex: colorIndex ?? this.colorIndex,
    bgImageIndex: bgImageIndex ?? this.bgImageIndex,
    imageAttachments: imageAttachments ?? this.imageAttachments,
    audioAttachments: audioAttachments ?? this.audioAttachments,
    linkAttachments: linkAttachments ?? this.linkAttachments,
    removedLinkPreviews: removedLinkPreviews.present
        ? removedLinkPreviews.value
        : this.removedLinkPreviews,
    isArchived: isArchived ?? this.isArchived,
    isDeleted: isDeleted ?? this.isDeleted,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    isPinned: isPinned ?? this.isPinned,
    sortIndex: sortIndex ?? this.sortIndex,
  );
  Memo copyWithCompanion(MemosCompanion data) {
    return Memo(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      title: data.title.present ? data.title.value : this.title,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      remoteFileId: data.remoteFileId.present
          ? data.remoteFileId.value
          : this.remoteFileId,
      remoteUpdatedAt: data.remoteUpdatedAt.present
          ? data.remoteUpdatedAt.value
          : this.remoteUpdatedAt,
      remoteRevision: data.remoteRevision.present
          ? data.remoteRevision.value
          : this.remoteRevision,
      remoteSchema: data.remoteSchema.present
          ? data.remoteSchema.value
          : this.remoteSchema,
      remoteExtras: data.remoteExtras.present
          ? data.remoteExtras.value
          : this.remoteExtras,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      bgImageIndex: data.bgImageIndex.present
          ? data.bgImageIndex.value
          : this.bgImageIndex,
      imageAttachments: data.imageAttachments.present
          ? data.imageAttachments.value
          : this.imageAttachments,
      audioAttachments: data.audioAttachments.present
          ? data.audioAttachments.value
          : this.audioAttachments,
      linkAttachments: data.linkAttachments.present
          ? data.linkAttachments.value
          : this.linkAttachments,
      removedLinkPreviews: data.removedLinkPreviews.present
          ? data.removedLinkPreviews.value
          : this.removedLinkPreviews,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      sortIndex: data.sortIndex.present ? data.sortIndex.value : this.sortIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Memo(')
          ..write('uuid: $uuid, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('remoteFileId: $remoteFileId, ')
          ..write('remoteUpdatedAt: $remoteUpdatedAt, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('remoteSchema: $remoteSchema, ')
          ..write('remoteExtras: $remoteExtras, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('bgImageIndex: $bgImageIndex, ')
          ..write('imageAttachments: $imageAttachments, ')
          ..write('audioAttachments: $audioAttachments, ')
          ..write('linkAttachments: $linkAttachments, ')
          ..write('removedLinkPreviews: $removedLinkPreviews, ')
          ..write('isArchived: $isArchived, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isPinned: $isPinned, ')
          ..write('sortIndex: $sortIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    uuid,
    title,
    createdAt,
    updatedAt,
    isSynced,
    remoteFileId,
    remoteUpdatedAt,
    remoteRevision,
    remoteSchema,
    remoteExtras,
    colorIndex,
    bgImageIndex,
    imageAttachments,
    audioAttachments,
    linkAttachments,
    removedLinkPreviews,
    isArchived,
    isDeleted,
    deletedAt,
    isPinned,
    sortIndex,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Memo &&
          other.uuid == this.uuid &&
          other.title == this.title &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.isSynced == this.isSynced &&
          other.remoteFileId == this.remoteFileId &&
          other.remoteUpdatedAt == this.remoteUpdatedAt &&
          other.remoteRevision == this.remoteRevision &&
          other.remoteSchema == this.remoteSchema &&
          other.remoteExtras == this.remoteExtras &&
          other.colorIndex == this.colorIndex &&
          other.bgImageIndex == this.bgImageIndex &&
          other.imageAttachments == this.imageAttachments &&
          other.audioAttachments == this.audioAttachments &&
          other.linkAttachments == this.linkAttachments &&
          other.removedLinkPreviews == this.removedLinkPreviews &&
          other.isArchived == this.isArchived &&
          other.isDeleted == this.isDeleted &&
          other.deletedAt == this.deletedAt &&
          other.isPinned == this.isPinned &&
          other.sortIndex == this.sortIndex);
}

class MemosCompanion extends UpdateCompanion<Memo> {
  final Value<String> uuid;
  final Value<String> title;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> isSynced;
  final Value<String?> remoteFileId;
  final Value<DateTime?> remoteUpdatedAt;
  final Value<DateTime?> remoteRevision;
  final Value<int?> remoteSchema;
  final Value<String?> remoteExtras;
  final Value<int> colorIndex;
  final Value<int> bgImageIndex;
  final Value<String> imageAttachments;
  final Value<String> audioAttachments;
  final Value<String> linkAttachments;
  final Value<String?> removedLinkPreviews;
  final Value<bool> isArchived;
  final Value<bool> isDeleted;
  final Value<DateTime?> deletedAt;
  final Value<bool> isPinned;
  final Value<int> sortIndex;
  final Value<int> rowid;
  const MemosCompanion({
    this.uuid = const Value.absent(),
    this.title = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.remoteFileId = const Value.absent(),
    this.remoteUpdatedAt = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.remoteSchema = const Value.absent(),
    this.remoteExtras = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.bgImageIndex = const Value.absent(),
    this.imageAttachments = const Value.absent(),
    this.audioAttachments = const Value.absent(),
    this.linkAttachments = const Value.absent(),
    this.removedLinkPreviews = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemosCompanion.insert({
    required String uuid,
    this.title = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.isSynced = const Value.absent(),
    this.remoteFileId = const Value.absent(),
    this.remoteUpdatedAt = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.remoteSchema = const Value.absent(),
    this.remoteExtras = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.bgImageIndex = const Value.absent(),
    this.imageAttachments = const Value.absent(),
    this.audioAttachments = const Value.absent(),
    this.linkAttachments = const Value.absent(),
    this.removedLinkPreviews = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.sortIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Memo> custom({
    Expression<String>? uuid,
    Expression<String>? title,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isSynced,
    Expression<String>? remoteFileId,
    Expression<DateTime>? remoteUpdatedAt,
    Expression<DateTime>? remoteRevision,
    Expression<int>? remoteSchema,
    Expression<String>? remoteExtras,
    Expression<int>? colorIndex,
    Expression<int>? bgImageIndex,
    Expression<String>? imageAttachments,
    Expression<String>? audioAttachments,
    Expression<String>? linkAttachments,
    Expression<String>? removedLinkPreviews,
    Expression<bool>? isArchived,
    Expression<bool>? isDeleted,
    Expression<DateTime>? deletedAt,
    Expression<bool>? isPinned,
    Expression<int>? sortIndex,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (title != null) 'title': title,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (remoteFileId != null) 'remote_file_id': remoteFileId,
      if (remoteUpdatedAt != null) 'remote_updated_at': remoteUpdatedAt,
      if (remoteRevision != null) 'remote_revision': remoteRevision,
      if (remoteSchema != null) 'remote_schema': remoteSchema,
      if (remoteExtras != null) 'remote_extras': remoteExtras,
      if (colorIndex != null) 'color_index': colorIndex,
      if (bgImageIndex != null) 'bg_image_index': bgImageIndex,
      if (imageAttachments != null) 'image_attachments': imageAttachments,
      if (audioAttachments != null) 'audio_attachments': audioAttachments,
      if (linkAttachments != null) 'link_attachments': linkAttachments,
      if (removedLinkPreviews != null)
        'removed_link_previews': removedLinkPreviews,
      if (isArchived != null) 'is_archived': isArchived,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (isPinned != null) 'is_pinned': isPinned,
      if (sortIndex != null) 'sort_index': sortIndex,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemosCompanion copyWith({
    Value<String>? uuid,
    Value<String>? title,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? isSynced,
    Value<String?>? remoteFileId,
    Value<DateTime?>? remoteUpdatedAt,
    Value<DateTime?>? remoteRevision,
    Value<int?>? remoteSchema,
    Value<String?>? remoteExtras,
    Value<int>? colorIndex,
    Value<int>? bgImageIndex,
    Value<String>? imageAttachments,
    Value<String>? audioAttachments,
    Value<String>? linkAttachments,
    Value<String?>? removedLinkPreviews,
    Value<bool>? isArchived,
    Value<bool>? isDeleted,
    Value<DateTime?>? deletedAt,
    Value<bool>? isPinned,
    Value<int>? sortIndex,
    Value<int>? rowid,
  }) {
    return MemosCompanion(
      uuid: uuid ?? this.uuid,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      remoteFileId: remoteFileId ?? this.remoteFileId,
      remoteUpdatedAt: remoteUpdatedAt ?? this.remoteUpdatedAt,
      remoteRevision: remoteRevision ?? this.remoteRevision,
      remoteSchema: remoteSchema ?? this.remoteSchema,
      remoteExtras: remoteExtras ?? this.remoteExtras,
      colorIndex: colorIndex ?? this.colorIndex,
      bgImageIndex: bgImageIndex ?? this.bgImageIndex,
      imageAttachments: imageAttachments ?? this.imageAttachments,
      audioAttachments: audioAttachments ?? this.audioAttachments,
      linkAttachments: linkAttachments ?? this.linkAttachments,
      removedLinkPreviews: removedLinkPreviews ?? this.removedLinkPreviews,
      isArchived: isArchived ?? this.isArchived,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      isPinned: isPinned ?? this.isPinned,
      sortIndex: sortIndex ?? this.sortIndex,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (remoteFileId.present) {
      map['remote_file_id'] = Variable<String>(remoteFileId.value);
    }
    if (remoteUpdatedAt.present) {
      map['remote_updated_at'] = Variable<DateTime>(remoteUpdatedAt.value);
    }
    if (remoteRevision.present) {
      map['remote_revision'] = Variable<DateTime>(remoteRevision.value);
    }
    if (remoteSchema.present) {
      map['remote_schema'] = Variable<int>(remoteSchema.value);
    }
    if (remoteExtras.present) {
      map['remote_extras'] = Variable<String>(remoteExtras.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (bgImageIndex.present) {
      map['bg_image_index'] = Variable<int>(bgImageIndex.value);
    }
    if (imageAttachments.present) {
      map['image_attachments'] = Variable<String>(imageAttachments.value);
    }
    if (audioAttachments.present) {
      map['audio_attachments'] = Variable<String>(audioAttachments.value);
    }
    if (linkAttachments.present) {
      map['link_attachments'] = Variable<String>(linkAttachments.value);
    }
    if (removedLinkPreviews.present) {
      map['removed_link_previews'] = Variable<String>(
        removedLinkPreviews.value,
      );
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (sortIndex.present) {
      map['sort_index'] = Variable<int>(sortIndex.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemosCompanion(')
          ..write('uuid: $uuid, ')
          ..write('title: $title, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('remoteFileId: $remoteFileId, ')
          ..write('remoteUpdatedAt: $remoteUpdatedAt, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('remoteSchema: $remoteSchema, ')
          ..write('remoteExtras: $remoteExtras, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('bgImageIndex: $bgImageIndex, ')
          ..write('imageAttachments: $imageAttachments, ')
          ..write('audioAttachments: $audioAttachments, ')
          ..write('linkAttachments: $linkAttachments, ')
          ..write('removedLinkPreviews: $removedLinkPreviews, ')
          ..write('isArchived: $isArchived, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('isPinned: $isPinned, ')
          ..write('sortIndex: $sortIndex, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BlocksTable extends Blocks with TableInfo<$BlocksTable, Block> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memoUuidMeta = const VerificationMeta(
    'memoUuid',
  );
  @override
  late final GeneratedColumn<String> memoUuid = GeneratedColumn<String>(
    'memo_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES memos (uuid) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BlockType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BlockType>($BlocksTable.$convertertype);
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
  content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  ).withConverter<Map<String, dynamic>>($BlocksTable.$convertercontent);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isDeletedMeta = const VerificationMeta(
    'isDeleted',
  );
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
    'is_deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    memoUuid,
    type,
    content,
    sortOrder,
    isDeleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Block> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('memo_uuid')) {
      context.handle(
        _memoUuidMeta,
        memoUuid.isAcceptableOrUnknown(data['memo_uuid']!, _memoUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_memoUuidMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_deleted')) {
      context.handle(
        _isDeletedMeta,
        isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Block map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Block(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      memoUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo_uuid'],
      )!,
      type: $BlocksTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      content: $BlocksTable.$convertercontent.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}content'],
        )!,
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isDeleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_deleted'],
      )!,
    );
  }

  @override
  $BlocksTable createAlias(String alias) {
    return $BlocksTable(attachedDatabase, alias);
  }

  static TypeConverter<BlockType, String> $convertertype =
      const BlockTypeConverter();
  static TypeConverter<Map<String, dynamic>, String> $convertercontent =
      const MapConverter();
}

class Block extends DataClass implements Insertable<Block> {
  final int id;
  final String uuid;
  final String memoUuid;
  final BlockType type;
  final Map<String, dynamic> content;
  final int sortOrder;
  final bool isDeleted;
  const Block({
    required this.id,
    required this.uuid,
    required this.memoUuid,
    required this.type,
    required this.content,
    required this.sortOrder,
    required this.isDeleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['memo_uuid'] = Variable<String>(memoUuid);
    {
      map['type'] = Variable<String>($BlocksTable.$convertertype.toSql(type));
    }
    {
      map['content'] = Variable<String>(
        $BlocksTable.$convertercontent.toSql(content),
      );
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_deleted'] = Variable<bool>(isDeleted);
    return map;
  }

  BlocksCompanion toCompanion(bool nullToAbsent) {
    return BlocksCompanion(
      id: Value(id),
      uuid: Value(uuid),
      memoUuid: Value(memoUuid),
      type: Value(type),
      content: Value(content),
      sortOrder: Value(sortOrder),
      isDeleted: Value(isDeleted),
    );
  }

  factory Block.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Block(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      memoUuid: serializer.fromJson<String>(json['memoUuid']),
      type: serializer.fromJson<BlockType>(json['type']),
      content: serializer.fromJson<Map<String, dynamic>>(json['content']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'memoUuid': serializer.toJson<String>(memoUuid),
      'type': serializer.toJson<BlockType>(type),
      'content': serializer.toJson<Map<String, dynamic>>(content),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isDeleted': serializer.toJson<bool>(isDeleted),
    };
  }

  Block copyWith({
    int? id,
    String? uuid,
    String? memoUuid,
    BlockType? type,
    Map<String, dynamic>? content,
    int? sortOrder,
    bool? isDeleted,
  }) => Block(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    memoUuid: memoUuid ?? this.memoUuid,
    type: type ?? this.type,
    content: content ?? this.content,
    sortOrder: sortOrder ?? this.sortOrder,
    isDeleted: isDeleted ?? this.isDeleted,
  );
  Block copyWithCompanion(BlocksCompanion data) {
    return Block(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      memoUuid: data.memoUuid.present ? data.memoUuid.value : this.memoUuid,
      type: data.type.present ? data.type.value : this.type,
      content: data.content.present ? data.content.value : this.content,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Block(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('memoUuid: $memoUuid, ')
          ..write('type: $type, ')
          ..write('content: $content, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, uuid, memoUuid, type, content, sortOrder, isDeleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Block &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.memoUuid == this.memoUuid &&
          other.type == this.type &&
          other.content == this.content &&
          other.sortOrder == this.sortOrder &&
          other.isDeleted == this.isDeleted);
}

class BlocksCompanion extends UpdateCompanion<Block> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> memoUuid;
  final Value<BlockType> type;
  final Value<Map<String, dynamic>> content;
  final Value<int> sortOrder;
  final Value<bool> isDeleted;
  const BlocksCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.memoUuid = const Value.absent(),
    this.type = const Value.absent(),
    this.content = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isDeleted = const Value.absent(),
  });
  BlocksCompanion.insert({
    this.id = const Value.absent(),
    required String uuid,
    required String memoUuid,
    required BlockType type,
    this.content = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isDeleted = const Value.absent(),
  }) : uuid = Value(uuid),
       memoUuid = Value(memoUuid),
       type = Value(type);
  static Insertable<Block> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? memoUuid,
    Expression<String>? type,
    Expression<String>? content,
    Expression<int>? sortOrder,
    Expression<bool>? isDeleted,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (memoUuid != null) 'memo_uuid': memoUuid,
      if (type != null) 'type': type,
      if (content != null) 'content': content,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isDeleted != null) 'is_deleted': isDeleted,
    });
  }

  BlocksCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? memoUuid,
    Value<BlockType>? type,
    Value<Map<String, dynamic>>? content,
    Value<int>? sortOrder,
    Value<bool>? isDeleted,
  }) {
    return BlocksCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      memoUuid: memoUuid ?? this.memoUuid,
      type: type ?? this.type,
      content: content ?? this.content,
      sortOrder: sortOrder ?? this.sortOrder,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (memoUuid.present) {
      map['memo_uuid'] = Variable<String>(memoUuid.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $BlocksTable.$convertertype.toSql(type.value),
      );
    }
    if (content.present) {
      map['content'] = Variable<String>(
        $BlocksTable.$convertercontent.toSql(content.value),
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BlocksCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('memoUuid: $memoUuid, ')
          ..write('type: $type, ')
          ..write('content: $content, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isDeleted: $isDeleted')
          ..write(')'))
        .toString();
  }
}

class $SyncTombstonesTable extends SyncTombstones
    with TableInfo<$SyncTombstonesTable, SyncTombstone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncTombstonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteFileIdMeta = const VerificationMeta(
    'remoteFileId',
  );
  @override
  late final GeneratedColumn<String> remoteFileId = GeneratedColumn<String>(
    'remote_file_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteRevisionMeta = const VerificationMeta(
    'remoteRevision',
  );
  @override
  late final GeneratedColumn<DateTime> remoteRevision =
      GeneratedColumn<DateTime>(
        'remote_revision',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isUploadedMeta = const VerificationMeta(
    'isUploaded',
  );
  @override
  late final GeneratedColumn<bool> isUploaded = GeneratedColumn<bool>(
    'is_uploaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_uploaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    deletedAt,
    remoteFileId,
    remoteRevision,
    isUploaded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_tombstones';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncTombstone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_deletedAtMeta);
    }
    if (data.containsKey('remote_file_id')) {
      context.handle(
        _remoteFileIdMeta,
        remoteFileId.isAcceptableOrUnknown(
          data['remote_file_id']!,
          _remoteFileIdMeta,
        ),
      );
    }
    if (data.containsKey('remote_revision')) {
      context.handle(
        _remoteRevisionMeta,
        remoteRevision.isAcceptableOrUnknown(
          data['remote_revision']!,
          _remoteRevisionMeta,
        ),
      );
    }
    if (data.containsKey('is_uploaded')) {
      context.handle(
        _isUploadedMeta,
        isUploaded.isAcceptableOrUnknown(data['is_uploaded']!, _isUploadedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  SyncTombstone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncTombstone(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      )!,
      remoteFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_file_id'],
      ),
      remoteRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}remote_revision'],
      ),
      isUploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_uploaded'],
      )!,
    );
  }

  @override
  $SyncTombstonesTable createAlias(String alias) {
    return $SyncTombstonesTable(attachedDatabase, alias);
  }
}

class SyncTombstone extends DataClass implements Insertable<SyncTombstone> {
  final String uuid;

  /// When the note was permanently deleted (UTC).
  final DateTime deletedAt;

  /// Remote path of the file that must carry the tombstone. Local-only.
  final String? remoteFileId;

  /// Remote modified time of the tombstone file after it was published. A
  /// different value means another device wrote to that path again (an old
  /// client re-uploading the note), so the tombstone is published once more.
  final DateTime? remoteRevision;

  /// Whether the backend already accepted the tombstone.
  final bool isUploaded;
  const SyncTombstone({
    required this.uuid,
    required this.deletedAt,
    this.remoteFileId,
    this.remoteRevision,
    required this.isUploaded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['deleted_at'] = Variable<DateTime>(deletedAt);
    if (!nullToAbsent || remoteFileId != null) {
      map['remote_file_id'] = Variable<String>(remoteFileId);
    }
    if (!nullToAbsent || remoteRevision != null) {
      map['remote_revision'] = Variable<DateTime>(remoteRevision);
    }
    map['is_uploaded'] = Variable<bool>(isUploaded);
    return map;
  }

  SyncTombstonesCompanion toCompanion(bool nullToAbsent) {
    return SyncTombstonesCompanion(
      uuid: Value(uuid),
      deletedAt: Value(deletedAt),
      remoteFileId: remoteFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteFileId),
      remoteRevision: remoteRevision == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteRevision),
      isUploaded: Value(isUploaded),
    );
  }

  factory SyncTombstone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncTombstone(
      uuid: serializer.fromJson<String>(json['uuid']),
      deletedAt: serializer.fromJson<DateTime>(json['deletedAt']),
      remoteFileId: serializer.fromJson<String?>(json['remoteFileId']),
      remoteRevision: serializer.fromJson<DateTime?>(json['remoteRevision']),
      isUploaded: serializer.fromJson<bool>(json['isUploaded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'deletedAt': serializer.toJson<DateTime>(deletedAt),
      'remoteFileId': serializer.toJson<String?>(remoteFileId),
      'remoteRevision': serializer.toJson<DateTime?>(remoteRevision),
      'isUploaded': serializer.toJson<bool>(isUploaded),
    };
  }

  SyncTombstone copyWith({
    String? uuid,
    DateTime? deletedAt,
    Value<String?> remoteFileId = const Value.absent(),
    Value<DateTime?> remoteRevision = const Value.absent(),
    bool? isUploaded,
  }) => SyncTombstone(
    uuid: uuid ?? this.uuid,
    deletedAt: deletedAt ?? this.deletedAt,
    remoteFileId: remoteFileId.present ? remoteFileId.value : this.remoteFileId,
    remoteRevision: remoteRevision.present
        ? remoteRevision.value
        : this.remoteRevision,
    isUploaded: isUploaded ?? this.isUploaded,
  );
  SyncTombstone copyWithCompanion(SyncTombstonesCompanion data) {
    return SyncTombstone(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      remoteFileId: data.remoteFileId.present
          ? data.remoteFileId.value
          : this.remoteFileId,
      remoteRevision: data.remoteRevision.present
          ? data.remoteRevision.value
          : this.remoteRevision,
      isUploaded: data.isUploaded.present
          ? data.isUploaded.value
          : this.isUploaded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncTombstone(')
          ..write('uuid: $uuid, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('remoteFileId: $remoteFileId, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('isUploaded: $isUploaded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, deletedAt, remoteFileId, remoteRevision, isUploaded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncTombstone &&
          other.uuid == this.uuid &&
          other.deletedAt == this.deletedAt &&
          other.remoteFileId == this.remoteFileId &&
          other.remoteRevision == this.remoteRevision &&
          other.isUploaded == this.isUploaded);
}

class SyncTombstonesCompanion extends UpdateCompanion<SyncTombstone> {
  final Value<String> uuid;
  final Value<DateTime> deletedAt;
  final Value<String?> remoteFileId;
  final Value<DateTime?> remoteRevision;
  final Value<bool> isUploaded;
  final Value<int> rowid;
  const SyncTombstonesCompanion({
    this.uuid = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.remoteFileId = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.isUploaded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncTombstonesCompanion.insert({
    required String uuid,
    required DateTime deletedAt,
    this.remoteFileId = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.isUploaded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       deletedAt = Value(deletedAt);
  static Insertable<SyncTombstone> custom({
    Expression<String>? uuid,
    Expression<DateTime>? deletedAt,
    Expression<String>? remoteFileId,
    Expression<DateTime>? remoteRevision,
    Expression<bool>? isUploaded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (remoteFileId != null) 'remote_file_id': remoteFileId,
      if (remoteRevision != null) 'remote_revision': remoteRevision,
      if (isUploaded != null) 'is_uploaded': isUploaded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncTombstonesCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? deletedAt,
    Value<String?>? remoteFileId,
    Value<DateTime?>? remoteRevision,
    Value<bool>? isUploaded,
    Value<int>? rowid,
  }) {
    return SyncTombstonesCompanion(
      uuid: uuid ?? this.uuid,
      deletedAt: deletedAt ?? this.deletedAt,
      remoteFileId: remoteFileId ?? this.remoteFileId,
      remoteRevision: remoteRevision ?? this.remoteRevision,
      isUploaded: isUploaded ?? this.isUploaded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (remoteFileId.present) {
      map['remote_file_id'] = Variable<String>(remoteFileId.value);
    }
    if (remoteRevision.present) {
      map['remote_revision'] = Variable<DateTime>(remoteRevision.value);
    }
    if (isUploaded.present) {
      map['is_uploaded'] = Variable<bool>(isUploaded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncTombstonesCompanion(')
          ..write('uuid: $uuid, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('remoteFileId: $remoteFileId, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('isUploaded: $isUploaded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentSyncTable extends AttachmentSync
    with TableInfo<$AttachmentSyncTable, AttachmentSyncData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentSyncTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _attachmentIdMeta = const VerificationMeta(
    'attachmentId',
  );
  @override
  late final GeneratedColumn<String> attachmentId = GeneratedColumn<String>(
    'attachment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memoUuidMeta = const VerificationMeta(
    'memoUuid',
  );
  @override
  late final GeneratedColumn<String> memoUuid = GeneratedColumn<String>(
    'memo_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteFileIdMeta = const VerificationMeta(
    'remoteFileId',
  );
  @override
  late final GeneratedColumn<String> remoteFileId = GeneratedColumn<String>(
    'remote_file_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isUploadedMeta = const VerificationMeta(
    'isUploaded',
  );
  @override
  late final GeneratedColumn<bool> isUploaded = GeneratedColumn<bool>(
    'is_uploaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_uploaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isEncryptedMeta = const VerificationMeta(
    'isEncrypted',
  );
  @override
  late final GeneratedColumn<bool> isEncrypted = GeneratedColumn<bool>(
    'is_encrypted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_encrypted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _firstUnreferencedAtMeta =
      const VerificationMeta('firstUnreferencedAt');
  @override
  late final GeneratedColumn<DateTime> firstUnreferencedAt =
      GeneratedColumn<DateTime>(
        'first_unreferenced_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    attachmentId,
    memoUuid,
    relativePath,
    remoteFileId,
    isUploaded,
    isEncrypted,
    firstUnreferencedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachment_sync';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttachmentSyncData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('attachment_id')) {
      context.handle(
        _attachmentIdMeta,
        attachmentId.isAcceptableOrUnknown(
          data['attachment_id']!,
          _attachmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attachmentIdMeta);
    }
    if (data.containsKey('memo_uuid')) {
      context.handle(
        _memoUuidMeta,
        memoUuid.isAcceptableOrUnknown(data['memo_uuid']!, _memoUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_memoUuidMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('remote_file_id')) {
      context.handle(
        _remoteFileIdMeta,
        remoteFileId.isAcceptableOrUnknown(
          data['remote_file_id']!,
          _remoteFileIdMeta,
        ),
      );
    }
    if (data.containsKey('is_uploaded')) {
      context.handle(
        _isUploadedMeta,
        isUploaded.isAcceptableOrUnknown(data['is_uploaded']!, _isUploadedMeta),
      );
    }
    if (data.containsKey('is_encrypted')) {
      context.handle(
        _isEncryptedMeta,
        isEncrypted.isAcceptableOrUnknown(
          data['is_encrypted']!,
          _isEncryptedMeta,
        ),
      );
    }
    if (data.containsKey('first_unreferenced_at')) {
      context.handle(
        _firstUnreferencedAtMeta,
        firstUnreferencedAt.isAcceptableOrUnknown(
          data['first_unreferenced_at']!,
          _firstUnreferencedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {attachmentId};
  @override
  AttachmentSyncData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttachmentSyncData(
      attachmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachment_id'],
      )!,
      memoUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo_uuid'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      remoteFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_file_id'],
      ),
      isUploaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_uploaded'],
      )!,
      isEncrypted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_encrypted'],
      )!,
      firstUnreferencedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_unreferenced_at'],
      ),
    );
  }

  @override
  $AttachmentSyncTable createAlias(String alias) {
    return $AttachmentSyncTable(attachedDatabase, alias);
  }
}

class AttachmentSyncData extends DataClass
    implements Insertable<AttachmentSyncData> {
  /// File name without the extension, shared by every note that uses the file.
  final String attachmentId;

  /// Note the file was imported for. Informational: the real references are
  /// read from every note's `imageAttachments` list.
  final String memoUuid;

  /// Path relative to the app support folder, as stored in the note.
  final String relativePath;

  /// Remote id of the uploaded file (a path on WebDAV, a file id on kDrive).
  /// Null until this device uploads it, and for a file it only downloaded.
  final String? remoteFileId;

  /// Whether the remote copy matches the current file and encryption setting.
  final bool isUploaded;

  /// Whether the remote copy was written encrypted. A different value from the
  /// backend's current setting is what makes the file be uploaded again, the
  /// same rule the note payload follows.
  final bool isEncrypted;

  /// First sync cycle that found no note referencing the file.
  ///
  /// The reference set is only what this device can see, so a file is not
  /// deleted at the first sighting: it waits for the configured delay, which
  /// covers a device that still holds a note using it. Cleared as soon as a
  /// note references the file again.
  final DateTime? firstUnreferencedAt;
  const AttachmentSyncData({
    required this.attachmentId,
    required this.memoUuid,
    required this.relativePath,
    this.remoteFileId,
    required this.isUploaded,
    required this.isEncrypted,
    this.firstUnreferencedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['attachment_id'] = Variable<String>(attachmentId);
    map['memo_uuid'] = Variable<String>(memoUuid);
    map['relative_path'] = Variable<String>(relativePath);
    if (!nullToAbsent || remoteFileId != null) {
      map['remote_file_id'] = Variable<String>(remoteFileId);
    }
    map['is_uploaded'] = Variable<bool>(isUploaded);
    map['is_encrypted'] = Variable<bool>(isEncrypted);
    if (!nullToAbsent || firstUnreferencedAt != null) {
      map['first_unreferenced_at'] = Variable<DateTime>(firstUnreferencedAt);
    }
    return map;
  }

  AttachmentSyncCompanion toCompanion(bool nullToAbsent) {
    return AttachmentSyncCompanion(
      attachmentId: Value(attachmentId),
      memoUuid: Value(memoUuid),
      relativePath: Value(relativePath),
      remoteFileId: remoteFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteFileId),
      isUploaded: Value(isUploaded),
      isEncrypted: Value(isEncrypted),
      firstUnreferencedAt: firstUnreferencedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(firstUnreferencedAt),
    );
  }

  factory AttachmentSyncData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttachmentSyncData(
      attachmentId: serializer.fromJson<String>(json['attachmentId']),
      memoUuid: serializer.fromJson<String>(json['memoUuid']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      remoteFileId: serializer.fromJson<String?>(json['remoteFileId']),
      isUploaded: serializer.fromJson<bool>(json['isUploaded']),
      isEncrypted: serializer.fromJson<bool>(json['isEncrypted']),
      firstUnreferencedAt: serializer.fromJson<DateTime?>(
        json['firstUnreferencedAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'attachmentId': serializer.toJson<String>(attachmentId),
      'memoUuid': serializer.toJson<String>(memoUuid),
      'relativePath': serializer.toJson<String>(relativePath),
      'remoteFileId': serializer.toJson<String?>(remoteFileId),
      'isUploaded': serializer.toJson<bool>(isUploaded),
      'isEncrypted': serializer.toJson<bool>(isEncrypted),
      'firstUnreferencedAt': serializer.toJson<DateTime?>(firstUnreferencedAt),
    };
  }

  AttachmentSyncData copyWith({
    String? attachmentId,
    String? memoUuid,
    String? relativePath,
    Value<String?> remoteFileId = const Value.absent(),
    bool? isUploaded,
    bool? isEncrypted,
    Value<DateTime?> firstUnreferencedAt = const Value.absent(),
  }) => AttachmentSyncData(
    attachmentId: attachmentId ?? this.attachmentId,
    memoUuid: memoUuid ?? this.memoUuid,
    relativePath: relativePath ?? this.relativePath,
    remoteFileId: remoteFileId.present ? remoteFileId.value : this.remoteFileId,
    isUploaded: isUploaded ?? this.isUploaded,
    isEncrypted: isEncrypted ?? this.isEncrypted,
    firstUnreferencedAt: firstUnreferencedAt.present
        ? firstUnreferencedAt.value
        : this.firstUnreferencedAt,
  );
  AttachmentSyncData copyWithCompanion(AttachmentSyncCompanion data) {
    return AttachmentSyncData(
      attachmentId: data.attachmentId.present
          ? data.attachmentId.value
          : this.attachmentId,
      memoUuid: data.memoUuid.present ? data.memoUuid.value : this.memoUuid,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      remoteFileId: data.remoteFileId.present
          ? data.remoteFileId.value
          : this.remoteFileId,
      isUploaded: data.isUploaded.present
          ? data.isUploaded.value
          : this.isUploaded,
      isEncrypted: data.isEncrypted.present
          ? data.isEncrypted.value
          : this.isEncrypted,
      firstUnreferencedAt: data.firstUnreferencedAt.present
          ? data.firstUnreferencedAt.value
          : this.firstUnreferencedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentSyncData(')
          ..write('attachmentId: $attachmentId, ')
          ..write('memoUuid: $memoUuid, ')
          ..write('relativePath: $relativePath, ')
          ..write('remoteFileId: $remoteFileId, ')
          ..write('isUploaded: $isUploaded, ')
          ..write('isEncrypted: $isEncrypted, ')
          ..write('firstUnreferencedAt: $firstUnreferencedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    attachmentId,
    memoUuid,
    relativePath,
    remoteFileId,
    isUploaded,
    isEncrypted,
    firstUnreferencedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttachmentSyncData &&
          other.attachmentId == this.attachmentId &&
          other.memoUuid == this.memoUuid &&
          other.relativePath == this.relativePath &&
          other.remoteFileId == this.remoteFileId &&
          other.isUploaded == this.isUploaded &&
          other.isEncrypted == this.isEncrypted &&
          other.firstUnreferencedAt == this.firstUnreferencedAt);
}

class AttachmentSyncCompanion extends UpdateCompanion<AttachmentSyncData> {
  final Value<String> attachmentId;
  final Value<String> memoUuid;
  final Value<String> relativePath;
  final Value<String?> remoteFileId;
  final Value<bool> isUploaded;
  final Value<bool> isEncrypted;
  final Value<DateTime?> firstUnreferencedAt;
  final Value<int> rowid;
  const AttachmentSyncCompanion({
    this.attachmentId = const Value.absent(),
    this.memoUuid = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.remoteFileId = const Value.absent(),
    this.isUploaded = const Value.absent(),
    this.isEncrypted = const Value.absent(),
    this.firstUnreferencedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentSyncCompanion.insert({
    required String attachmentId,
    required String memoUuid,
    required String relativePath,
    this.remoteFileId = const Value.absent(),
    this.isUploaded = const Value.absent(),
    this.isEncrypted = const Value.absent(),
    this.firstUnreferencedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : attachmentId = Value(attachmentId),
       memoUuid = Value(memoUuid),
       relativePath = Value(relativePath);
  static Insertable<AttachmentSyncData> custom({
    Expression<String>? attachmentId,
    Expression<String>? memoUuid,
    Expression<String>? relativePath,
    Expression<String>? remoteFileId,
    Expression<bool>? isUploaded,
    Expression<bool>? isEncrypted,
    Expression<DateTime>? firstUnreferencedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (attachmentId != null) 'attachment_id': attachmentId,
      if (memoUuid != null) 'memo_uuid': memoUuid,
      if (relativePath != null) 'relative_path': relativePath,
      if (remoteFileId != null) 'remote_file_id': remoteFileId,
      if (isUploaded != null) 'is_uploaded': isUploaded,
      if (isEncrypted != null) 'is_encrypted': isEncrypted,
      if (firstUnreferencedAt != null)
        'first_unreferenced_at': firstUnreferencedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentSyncCompanion copyWith({
    Value<String>? attachmentId,
    Value<String>? memoUuid,
    Value<String>? relativePath,
    Value<String?>? remoteFileId,
    Value<bool>? isUploaded,
    Value<bool>? isEncrypted,
    Value<DateTime?>? firstUnreferencedAt,
    Value<int>? rowid,
  }) {
    return AttachmentSyncCompanion(
      attachmentId: attachmentId ?? this.attachmentId,
      memoUuid: memoUuid ?? this.memoUuid,
      relativePath: relativePath ?? this.relativePath,
      remoteFileId: remoteFileId ?? this.remoteFileId,
      isUploaded: isUploaded ?? this.isUploaded,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      firstUnreferencedAt: firstUnreferencedAt ?? this.firstUnreferencedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (attachmentId.present) {
      map['attachment_id'] = Variable<String>(attachmentId.value);
    }
    if (memoUuid.present) {
      map['memo_uuid'] = Variable<String>(memoUuid.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (remoteFileId.present) {
      map['remote_file_id'] = Variable<String>(remoteFileId.value);
    }
    if (isUploaded.present) {
      map['is_uploaded'] = Variable<bool>(isUploaded.value);
    }
    if (isEncrypted.present) {
      map['is_encrypted'] = Variable<bool>(isEncrypted.value);
    }
    if (firstUnreferencedAt.present) {
      map['first_unreferenced_at'] = Variable<DateTime>(
        firstUnreferencedAt.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentSyncCompanion(')
          ..write('attachmentId: $attachmentId, ')
          ..write('memoUuid: $memoUuid, ')
          ..write('relativePath: $relativePath, ')
          ..write('remoteFileId: $remoteFileId, ')
          ..write('isUploaded: $isUploaded, ')
          ..write('isEncrypted: $isEncrypted, ')
          ..write('firstUnreferencedAt: $firstUnreferencedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  @override
  late final GeneratedColumn<DateTime> changedAt = GeneratedColumn<DateTime>(
    'changed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    key,
    color,
    createdAt,
    changedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_changedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}changed_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final String id;
  final String name;
  final String key;
  final int? color;
  final DateTime createdAt;
  final DateTime changedAt;
  final DateTime? deletedAt;
  const Tag({
    required this.id,
    required this.name,
    required this.key,
    this.color,
    required this.createdAt,
    required this.changedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<int>(color);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['changed_at'] = Variable<DateTime>(changedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      key: Value(key),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      createdAt: Value(createdAt),
      changedAt: Value(changedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      key: serializer.fromJson<String>(json['key']),
      color: serializer.fromJson<int?>(json['color']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      changedAt: serializer.fromJson<DateTime>(json['changedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'key': serializer.toJson<String>(key),
      'color': serializer.toJson<int?>(color),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'changedAt': serializer.toJson<DateTime>(changedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Tag copyWith({
    String? id,
    String? name,
    String? key,
    Value<int?> color = const Value.absent(),
    DateTime? createdAt,
    DateTime? changedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Tag(
    id: id ?? this.id,
    name: name ?? this.name,
    key: key ?? this.key,
    color: color.present ? color.value : this.color,
    createdAt: createdAt ?? this.createdAt,
    changedAt: changedAt ?? this.changedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      key: data.key.present ? data.key.value : this.key,
      color: data.color.present ? data.color.value : this.color,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('key: $key, ')
          ..write('color: $color, ')
          ..write('createdAt: $createdAt, ')
          ..write('changedAt: $changedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, key, color, createdAt, changedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.name == this.name &&
          other.key == this.key &&
          other.color == this.color &&
          other.createdAt == this.createdAt &&
          other.changedAt == this.changedAt &&
          other.deletedAt == this.deletedAt);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> key;
  final Value<int?> color;
  final Value<DateTime> createdAt;
  final Value<DateTime> changedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.key = const Value.absent(),
    this.color = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.changedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    required String name,
    required String key,
    this.color = const Value.absent(),
    required DateTime createdAt,
    required DateTime changedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       key = Value(key),
       createdAt = Value(createdAt),
       changedAt = Value(changedAt);
  static Insertable<Tag> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? key,
    Expression<int>? color,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? changedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (key != null) 'key': key,
      if (color != null) 'color': color,
      if (createdAt != null) 'created_at': createdAt,
      if (changedAt != null) 'changed_at': changedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? key,
    Value<int?>? color,
    Value<DateTime>? createdAt,
    Value<DateTime>? changedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      key: key ?? this.key,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      changedAt: changedAt ?? this.changedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<DateTime>(changedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('key: $key, ')
          ..write('color: $color, ')
          ..write('createdAt: $createdAt, ')
          ..write('changedAt: $changedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemoTagsTable extends MemoTags with TableInfo<$MemoTagsTable, MemoTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _memoUuidMeta = const VerificationMeta(
    'memoUuid',
  );
  @override
  late final GeneratedColumn<String> memoUuid = GeneratedColumn<String>(
    'memo_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES memos (uuid) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [memoUuid, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memo_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemoTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('memo_uuid')) {
      context.handle(
        _memoUuidMeta,
        memoUuid.isAcceptableOrUnknown(data['memo_uuid']!, _memoUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_memoUuidMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {memoUuid, tagId};
  @override
  MemoTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemoTag(
      memoUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}memo_uuid'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $MemoTagsTable createAlias(String alias) {
    return $MemoTagsTable(attachedDatabase, alias);
  }
}

class MemoTag extends DataClass implements Insertable<MemoTag> {
  final String memoUuid;
  final String tagId;
  const MemoTag({required this.memoUuid, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['memo_uuid'] = Variable<String>(memoUuid);
    map['tag_id'] = Variable<String>(tagId);
    return map;
  }

  MemoTagsCompanion toCompanion(bool nullToAbsent) {
    return MemoTagsCompanion(memoUuid: Value(memoUuid), tagId: Value(tagId));
  }

  factory MemoTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemoTag(
      memoUuid: serializer.fromJson<String>(json['memoUuid']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'memoUuid': serializer.toJson<String>(memoUuid),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  MemoTag copyWith({String? memoUuid, String? tagId}) =>
      MemoTag(memoUuid: memoUuid ?? this.memoUuid, tagId: tagId ?? this.tagId);
  MemoTag copyWithCompanion(MemoTagsCompanion data) {
    return MemoTag(
      memoUuid: data.memoUuid.present ? data.memoUuid.value : this.memoUuid,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemoTag(')
          ..write('memoUuid: $memoUuid, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(memoUuid, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemoTag &&
          other.memoUuid == this.memoUuid &&
          other.tagId == this.tagId);
}

class MemoTagsCompanion extends UpdateCompanion<MemoTag> {
  final Value<String> memoUuid;
  final Value<String> tagId;
  final Value<int> rowid;
  const MemoTagsCompanion({
    this.memoUuid = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemoTagsCompanion.insert({
    required String memoUuid,
    required String tagId,
    this.rowid = const Value.absent(),
  }) : memoUuid = Value(memoUuid),
       tagId = Value(tagId);
  static Insertable<MemoTag> custom({
    Expression<String>? memoUuid,
    Expression<String>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (memoUuid != null) 'memo_uuid': memoUuid,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemoTagsCompanion copyWith({
    Value<String>? memoUuid,
    Value<String>? tagId,
    Value<int>? rowid,
  }) {
    return MemoTagsCompanion(
      memoUuid: memoUuid ?? this.memoUuid,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (memoUuid.present) {
      map['memo_uuid'] = Variable<String>(memoUuid.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoTagsCompanion(')
          ..write('memoUuid: $memoUuid, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MemosTable memos = $MemosTable(this);
  late final $BlocksTable blocks = $BlocksTable(this);
  late final $SyncTombstonesTable syncTombstones = $SyncTombstonesTable(this);
  late final $AttachmentSyncTable attachmentSync = $AttachmentSyncTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $MemoTagsTable memoTags = $MemoTagsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    memos,
    blocks,
    syncTombstones,
    attachmentSync,
    tags,
    memoTags,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'memos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('blocks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'memos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('memo_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('memo_tags', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MemosTableCreateCompanionBuilder =
    MemosCompanion Function({
      required String uuid,
      Value<String> title,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<bool> isSynced,
      Value<String?> remoteFileId,
      Value<DateTime?> remoteUpdatedAt,
      Value<DateTime?> remoteRevision,
      Value<int?> remoteSchema,
      Value<String?> remoteExtras,
      Value<int> colorIndex,
      Value<int> bgImageIndex,
      Value<String> imageAttachments,
      Value<String> audioAttachments,
      Value<String> linkAttachments,
      Value<String?> removedLinkPreviews,
      Value<bool> isArchived,
      Value<bool> isDeleted,
      Value<DateTime?> deletedAt,
      Value<bool> isPinned,
      Value<int> sortIndex,
      Value<int> rowid,
    });
typedef $$MemosTableUpdateCompanionBuilder =
    MemosCompanion Function({
      Value<String> uuid,
      Value<String> title,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> isSynced,
      Value<String?> remoteFileId,
      Value<DateTime?> remoteUpdatedAt,
      Value<DateTime?> remoteRevision,
      Value<int?> remoteSchema,
      Value<String?> remoteExtras,
      Value<int> colorIndex,
      Value<int> bgImageIndex,
      Value<String> imageAttachments,
      Value<String> audioAttachments,
      Value<String> linkAttachments,
      Value<String?> removedLinkPreviews,
      Value<bool> isArchived,
      Value<bool> isDeleted,
      Value<DateTime?> deletedAt,
      Value<bool> isPinned,
      Value<int> sortIndex,
      Value<int> rowid,
    });

final class $$MemosTableReferences
    extends BaseReferences<_$AppDatabase, $MemosTable, Memo> {
  $$MemosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BlocksTable, List<Block>> _blocksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.blocks,
    aliasName: 'memos__uuid__blocks__memo_uuid',
  );

  $$BlocksTableProcessedTableManager get blocksRefs {
    final manager = $$BlocksTableTableManager(
      $_db,
      $_db.blocks,
    ).filter((f) => f.memoUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!));

    final cache = $_typedResult.readTableOrNull(_blocksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MemoTagsTable, List<MemoTag>> _memoTagsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.memoTags,
    aliasName: 'memos__uuid__memo_tags__memo_uuid',
  );

  $$MemoTagsTableProcessedTableManager get memoTagsRefs {
    final manager = $$MemoTagsTableTableManager(
      $_db,
      $_db.memoTags,
    ).filter((f) => f.memoUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!));

    final cache = $_typedResult.readTableOrNull(_memoTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MemosTableFilterComposer extends Composer<_$AppDatabase, $MemosTable> {
  $$MemosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get remoteUpdatedAt => $composableBuilder(
    column: $table.remoteUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remoteSchema => $composableBuilder(
    column: $table.remoteSchema,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteExtras => $composableBuilder(
    column: $table.remoteExtras,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bgImageIndex => $composableBuilder(
    column: $table.bgImageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageAttachments => $composableBuilder(
    column: $table.imageAttachments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioAttachments => $composableBuilder(
    column: $table.audioAttachments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkAttachments => $composableBuilder(
    column: $table.linkAttachments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get removedLinkPreviews => $composableBuilder(
    column: $table.removedLinkPreviews,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> blocksRefs(
    Expression<bool> Function($$BlocksTableFilterComposer f) f,
  ) {
    final $$BlocksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.blocks,
      getReferencedColumn: (t) => t.memoUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BlocksTableFilterComposer(
            $db: $db,
            $table: $db.blocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> memoTagsRefs(
    Expression<bool> Function($$MemoTagsTableFilterComposer f) f,
  ) {
    final $$MemoTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.memoTags,
      getReferencedColumn: (t) => t.memoUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemoTagsTableFilterComposer(
            $db: $db,
            $table: $db.memoTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MemosTableOrderingComposer
    extends Composer<_$AppDatabase, $MemosTable> {
  $$MemosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get remoteUpdatedAt => $composableBuilder(
    column: $table.remoteUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remoteSchema => $composableBuilder(
    column: $table.remoteSchema,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteExtras => $composableBuilder(
    column: $table.remoteExtras,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bgImageIndex => $composableBuilder(
    column: $table.bgImageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageAttachments => $composableBuilder(
    column: $table.imageAttachments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioAttachments => $composableBuilder(
    column: $table.audioAttachments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkAttachments => $composableBuilder(
    column: $table.linkAttachments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get removedLinkPreviews => $composableBuilder(
    column: $table.removedLinkPreviews,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortIndex => $composableBuilder(
    column: $table.sortIndex,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemosTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemosTable> {
  $$MemosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get remoteUpdatedAt => $composableBuilder(
    column: $table.remoteUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remoteSchema => $composableBuilder(
    column: $table.remoteSchema,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteExtras => $composableBuilder(
    column: $table.remoteExtras,
    builder: (column) => column,
  );

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bgImageIndex => $composableBuilder(
    column: $table.bgImageIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageAttachments => $composableBuilder(
    column: $table.imageAttachments,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioAttachments => $composableBuilder(
    column: $table.audioAttachments,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkAttachments => $composableBuilder(
    column: $table.linkAttachments,
    builder: (column) => column,
  );

  GeneratedColumn<String> get removedLinkPreviews => $composableBuilder(
    column: $table.removedLinkPreviews,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<int> get sortIndex =>
      $composableBuilder(column: $table.sortIndex, builder: (column) => column);

  Expression<T> blocksRefs<T extends Object>(
    Expression<T> Function($$BlocksTableAnnotationComposer a) f,
  ) {
    final $$BlocksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.blocks,
      getReferencedColumn: (t) => t.memoUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BlocksTableAnnotationComposer(
            $db: $db,
            $table: $db.blocks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> memoTagsRefs<T extends Object>(
    Expression<T> Function($$MemoTagsTableAnnotationComposer a) f,
  ) {
    final $$MemoTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.memoTags,
      getReferencedColumn: (t) => t.memoUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemoTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.memoTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MemosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemosTable,
          Memo,
          $$MemosTableFilterComposer,
          $$MemosTableOrderingComposer,
          $$MemosTableAnnotationComposer,
          $$MemosTableCreateCompanionBuilder,
          $$MemosTableUpdateCompanionBuilder,
          (Memo, $$MemosTableReferences),
          Memo,
          PrefetchHooks Function({bool blocksRefs, bool memoTagsRefs})
        > {
  $$MemosTableTableManager(_$AppDatabase db, $MemosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<String?> remoteFileId = const Value.absent(),
                Value<DateTime?> remoteUpdatedAt = const Value.absent(),
                Value<DateTime?> remoteRevision = const Value.absent(),
                Value<int?> remoteSchema = const Value.absent(),
                Value<String?> remoteExtras = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<int> bgImageIndex = const Value.absent(),
                Value<String> imageAttachments = const Value.absent(),
                Value<String> audioAttachments = const Value.absent(),
                Value<String> linkAttachments = const Value.absent(),
                Value<String?> removedLinkPreviews = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemosCompanion(
                uuid: uuid,
                title: title,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isSynced: isSynced,
                remoteFileId: remoteFileId,
                remoteUpdatedAt: remoteUpdatedAt,
                remoteRevision: remoteRevision,
                remoteSchema: remoteSchema,
                remoteExtras: remoteExtras,
                colorIndex: colorIndex,
                bgImageIndex: bgImageIndex,
                imageAttachments: imageAttachments,
                audioAttachments: audioAttachments,
                linkAttachments: linkAttachments,
                removedLinkPreviews: removedLinkPreviews,
                isArchived: isArchived,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                isPinned: isPinned,
                sortIndex: sortIndex,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                Value<String> title = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<bool> isSynced = const Value.absent(),
                Value<String?> remoteFileId = const Value.absent(),
                Value<DateTime?> remoteUpdatedAt = const Value.absent(),
                Value<DateTime?> remoteRevision = const Value.absent(),
                Value<int?> remoteSchema = const Value.absent(),
                Value<String?> remoteExtras = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<int> bgImageIndex = const Value.absent(),
                Value<String> imageAttachments = const Value.absent(),
                Value<String> audioAttachments = const Value.absent(),
                Value<String> linkAttachments = const Value.absent(),
                Value<String?> removedLinkPreviews = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<int> sortIndex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemosCompanion.insert(
                uuid: uuid,
                title: title,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isSynced: isSynced,
                remoteFileId: remoteFileId,
                remoteUpdatedAt: remoteUpdatedAt,
                remoteRevision: remoteRevision,
                remoteSchema: remoteSchema,
                remoteExtras: remoteExtras,
                colorIndex: colorIndex,
                bgImageIndex: bgImageIndex,
                imageAttachments: imageAttachments,
                audioAttachments: audioAttachments,
                linkAttachments: linkAttachments,
                removedLinkPreviews: removedLinkPreviews,
                isArchived: isArchived,
                isDeleted: isDeleted,
                deletedAt: deletedAt,
                isPinned: isPinned,
                sortIndex: sortIndex,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$MemosTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({blocksRefs = false, memoTagsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (blocksRefs) db.blocks,
                if (memoTagsRefs) db.memoTags,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (blocksRefs)
                    await $_getPrefetchedData<Memo, $MemosTable, Block>(
                      currentTable: table,
                      referencedTable: $$MemosTableReferences._blocksRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$MemosTableReferences(db, table, p0).blocksRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.memoUuid == item.uuid),
                      typedResults: items,
                    ),
                  if (memoTagsRefs)
                    await $_getPrefetchedData<Memo, $MemosTable, MemoTag>(
                      currentTable: table,
                      referencedTable: $$MemosTableReferences
                          ._memoTagsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MemosTableReferences(db, table, p0).memoTagsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.memoUuid == item.uuid),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MemosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemosTable,
      Memo,
      $$MemosTableFilterComposer,
      $$MemosTableOrderingComposer,
      $$MemosTableAnnotationComposer,
      $$MemosTableCreateCompanionBuilder,
      $$MemosTableUpdateCompanionBuilder,
      (Memo, $$MemosTableReferences),
      Memo,
      PrefetchHooks Function({bool blocksRefs, bool memoTagsRefs})
    >;
typedef $$BlocksTableCreateCompanionBuilder =
    BlocksCompanion Function({
      Value<int> id,
      required String uuid,
      required String memoUuid,
      required BlockType type,
      Value<Map<String, dynamic>> content,
      Value<int> sortOrder,
      Value<bool> isDeleted,
    });
typedef $$BlocksTableUpdateCompanionBuilder =
    BlocksCompanion Function({
      Value<int> id,
      Value<String> uuid,
      Value<String> memoUuid,
      Value<BlockType> type,
      Value<Map<String, dynamic>> content,
      Value<int> sortOrder,
      Value<bool> isDeleted,
    });

final class $$BlocksTableReferences
    extends BaseReferences<_$AppDatabase, $BlocksTable, Block> {
  $$BlocksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MemosTable _memoUuidTable(_$AppDatabase db) =>
      db.memos.createAlias('blocks__memo_uuid__memos__uuid');

  $$MemosTableProcessedTableManager get memoUuid {
    final $_column = $_itemColumn<String>('memo_uuid')!;

    final manager = $$MemosTableTableManager(
      $_db,
      $_db.memos,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memoUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BlocksTableFilterComposer
    extends Composer<_$AppDatabase, $BlocksTable> {
  $$BlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BlockType, BlockType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<
    Map<String, dynamic>,
    Map<String, dynamic>,
    String
  >
  get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnFilters(column),
  );

  $$MemosTableFilterComposer get memoUuid {
    final $$MemosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memoUuid,
      referencedTable: $db.memos,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemosTableFilterComposer(
            $db: $db,
            $table: $db.memos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $BlocksTable> {
  $$BlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
    column: $table.isDeleted,
    builder: (column) => ColumnOrderings(column),
  );

  $$MemosTableOrderingComposer get memoUuid {
    final $$MemosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memoUuid,
      referencedTable: $db.memos,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemosTableOrderingComposer(
            $db: $db,
            $table: $db.memos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BlocksTable> {
  $$BlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BlockType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  $$MemosTableAnnotationComposer get memoUuid {
    final $$MemosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memoUuid,
      referencedTable: $db.memos,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemosTableAnnotationComposer(
            $db: $db,
            $table: $db.memos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BlocksTable,
          Block,
          $$BlocksTableFilterComposer,
          $$BlocksTableOrderingComposer,
          $$BlocksTableAnnotationComposer,
          $$BlocksTableCreateCompanionBuilder,
          $$BlocksTableUpdateCompanionBuilder,
          (Block, $$BlocksTableReferences),
          Block,
          PrefetchHooks Function({bool memoUuid})
        > {
  $$BlocksTableTableManager(_$AppDatabase db, $BlocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> memoUuid = const Value.absent(),
                Value<BlockType> type = const Value.absent(),
                Value<Map<String, dynamic>> content = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
              }) => BlocksCompanion(
                id: id,
                uuid: uuid,
                memoUuid: memoUuid,
                type: type,
                content: content,
                sortOrder: sortOrder,
                isDeleted: isDeleted,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String uuid,
                required String memoUuid,
                required BlockType type,
                Value<Map<String, dynamic>> content = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isDeleted = const Value.absent(),
              }) => BlocksCompanion.insert(
                id: id,
                uuid: uuid,
                memoUuid: memoUuid,
                type: type,
                content: content,
                sortOrder: sortOrder,
                isDeleted: isDeleted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$BlocksTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({memoUuid = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (memoUuid) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.memoUuid,
                                referencedTable: $$BlocksTableReferences
                                    ._memoUuidTable(db),
                                referencedColumn: $$BlocksTableReferences
                                    ._memoUuidTable(db)
                                    .uuid,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BlocksTable,
      Block,
      $$BlocksTableFilterComposer,
      $$BlocksTableOrderingComposer,
      $$BlocksTableAnnotationComposer,
      $$BlocksTableCreateCompanionBuilder,
      $$BlocksTableUpdateCompanionBuilder,
      (Block, $$BlocksTableReferences),
      Block,
      PrefetchHooks Function({bool memoUuid})
    >;
typedef $$SyncTombstonesTableCreateCompanionBuilder =
    SyncTombstonesCompanion Function({
      required String uuid,
      required DateTime deletedAt,
      Value<String?> remoteFileId,
      Value<DateTime?> remoteRevision,
      Value<bool> isUploaded,
      Value<int> rowid,
    });
typedef $$SyncTombstonesTableUpdateCompanionBuilder =
    SyncTombstonesCompanion Function({
      Value<String> uuid,
      Value<DateTime> deletedAt,
      Value<String?> remoteFileId,
      Value<DateTime?> remoteRevision,
      Value<bool> isUploaded,
      Value<int> rowid,
    });

class $$SyncTombstonesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUploaded => $composableBuilder(
    column: $table.isUploaded,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncTombstonesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUploaded => $composableBuilder(
    column: $table.isUploaded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncTombstonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUploaded => $composableBuilder(
    column: $table.isUploaded,
    builder: (column) => column,
  );
}

class $$SyncTombstonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncTombstonesTable,
          SyncTombstone,
          $$SyncTombstonesTableFilterComposer,
          $$SyncTombstonesTableOrderingComposer,
          $$SyncTombstonesTableAnnotationComposer,
          $$SyncTombstonesTableCreateCompanionBuilder,
          $$SyncTombstonesTableUpdateCompanionBuilder,
          (
            SyncTombstone,
            BaseReferences<_$AppDatabase, $SyncTombstonesTable, SyncTombstone>,
          ),
          SyncTombstone,
          PrefetchHooks Function()
        > {
  $$SyncTombstonesTableTableManager(
    _$AppDatabase db,
    $SyncTombstonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncTombstonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncTombstonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncTombstonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> deletedAt = const Value.absent(),
                Value<String?> remoteFileId = const Value.absent(),
                Value<DateTime?> remoteRevision = const Value.absent(),
                Value<bool> isUploaded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncTombstonesCompanion(
                uuid: uuid,
                deletedAt: deletedAt,
                remoteFileId: remoteFileId,
                remoteRevision: remoteRevision,
                isUploaded: isUploaded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required DateTime deletedAt,
                Value<String?> remoteFileId = const Value.absent(),
                Value<DateTime?> remoteRevision = const Value.absent(),
                Value<bool> isUploaded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncTombstonesCompanion.insert(
                uuid: uuid,
                deletedAt: deletedAt,
                remoteFileId: remoteFileId,
                remoteRevision: remoteRevision,
                isUploaded: isUploaded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncTombstonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncTombstonesTable,
      SyncTombstone,
      $$SyncTombstonesTableFilterComposer,
      $$SyncTombstonesTableOrderingComposer,
      $$SyncTombstonesTableAnnotationComposer,
      $$SyncTombstonesTableCreateCompanionBuilder,
      $$SyncTombstonesTableUpdateCompanionBuilder,
      (
        SyncTombstone,
        BaseReferences<_$AppDatabase, $SyncTombstonesTable, SyncTombstone>,
      ),
      SyncTombstone,
      PrefetchHooks Function()
    >;
typedef $$AttachmentSyncTableCreateCompanionBuilder =
    AttachmentSyncCompanion Function({
      required String attachmentId,
      required String memoUuid,
      required String relativePath,
      Value<String?> remoteFileId,
      Value<bool> isUploaded,
      Value<bool> isEncrypted,
      Value<DateTime?> firstUnreferencedAt,
      Value<int> rowid,
    });
typedef $$AttachmentSyncTableUpdateCompanionBuilder =
    AttachmentSyncCompanion Function({
      Value<String> attachmentId,
      Value<String> memoUuid,
      Value<String> relativePath,
      Value<String?> remoteFileId,
      Value<bool> isUploaded,
      Value<bool> isEncrypted,
      Value<DateTime?> firstUnreferencedAt,
      Value<int> rowid,
    });

class $$AttachmentSyncTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentSyncTable> {
  $$AttachmentSyncTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get attachmentId => $composableBuilder(
    column: $table.attachmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memoUuid => $composableBuilder(
    column: $table.memoUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUploaded => $composableBuilder(
    column: $table.isUploaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEncrypted => $composableBuilder(
    column: $table.isEncrypted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstUnreferencedAt => $composableBuilder(
    column: $table.firstUnreferencedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttachmentSyncTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentSyncTable> {
  $$AttachmentSyncTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get attachmentId => $composableBuilder(
    column: $table.attachmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memoUuid => $composableBuilder(
    column: $table.memoUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUploaded => $composableBuilder(
    column: $table.isUploaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEncrypted => $composableBuilder(
    column: $table.isEncrypted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstUnreferencedAt => $composableBuilder(
    column: $table.firstUnreferencedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttachmentSyncTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentSyncTable> {
  $$AttachmentSyncTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get attachmentId => $composableBuilder(
    column: $table.attachmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get memoUuid =>
      $composableBuilder(column: $table.memoUuid, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteFileId => $composableBuilder(
    column: $table.remoteFileId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isUploaded => $composableBuilder(
    column: $table.isUploaded,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEncrypted => $composableBuilder(
    column: $table.isEncrypted,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get firstUnreferencedAt => $composableBuilder(
    column: $table.firstUnreferencedAt,
    builder: (column) => column,
  );
}

class $$AttachmentSyncTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentSyncTable,
          AttachmentSyncData,
          $$AttachmentSyncTableFilterComposer,
          $$AttachmentSyncTableOrderingComposer,
          $$AttachmentSyncTableAnnotationComposer,
          $$AttachmentSyncTableCreateCompanionBuilder,
          $$AttachmentSyncTableUpdateCompanionBuilder,
          (
            AttachmentSyncData,
            BaseReferences<
              _$AppDatabase,
              $AttachmentSyncTable,
              AttachmentSyncData
            >,
          ),
          AttachmentSyncData,
          PrefetchHooks Function()
        > {
  $$AttachmentSyncTableTableManager(
    _$AppDatabase db,
    $AttachmentSyncTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentSyncTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentSyncTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentSyncTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> attachmentId = const Value.absent(),
                Value<String> memoUuid = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<String?> remoteFileId = const Value.absent(),
                Value<bool> isUploaded = const Value.absent(),
                Value<bool> isEncrypted = const Value.absent(),
                Value<DateTime?> firstUnreferencedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentSyncCompanion(
                attachmentId: attachmentId,
                memoUuid: memoUuid,
                relativePath: relativePath,
                remoteFileId: remoteFileId,
                isUploaded: isUploaded,
                isEncrypted: isEncrypted,
                firstUnreferencedAt: firstUnreferencedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String attachmentId,
                required String memoUuid,
                required String relativePath,
                Value<String?> remoteFileId = const Value.absent(),
                Value<bool> isUploaded = const Value.absent(),
                Value<bool> isEncrypted = const Value.absent(),
                Value<DateTime?> firstUnreferencedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentSyncCompanion.insert(
                attachmentId: attachmentId,
                memoUuid: memoUuid,
                relativePath: relativePath,
                remoteFileId: remoteFileId,
                isUploaded: isUploaded,
                isEncrypted: isEncrypted,
                firstUnreferencedAt: firstUnreferencedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttachmentSyncTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentSyncTable,
      AttachmentSyncData,
      $$AttachmentSyncTableFilterComposer,
      $$AttachmentSyncTableOrderingComposer,
      $$AttachmentSyncTableAnnotationComposer,
      $$AttachmentSyncTableCreateCompanionBuilder,
      $$AttachmentSyncTableUpdateCompanionBuilder,
      (
        AttachmentSyncData,
        BaseReferences<_$AppDatabase, $AttachmentSyncTable, AttachmentSyncData>,
      ),
      AttachmentSyncData,
      PrefetchHooks Function()
    >;
typedef $$TagsTableCreateCompanionBuilder =
    TagsCompanion Function({
      required String id,
      required String name,
      required String key,
      Value<int?> color,
      required DateTime createdAt,
      required DateTime changedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$TagsTableUpdateCompanionBuilder =
    TagsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> key,
      Value<int?> color,
      Value<DateTime> createdAt,
      Value<DateTime> changedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$TagsTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTable, Tag> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MemoTagsTable, List<MemoTag>> _memoTagsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.memoTags,
    aliasName: 'tags__id__memo_tags__tag_id',
  );

  $$MemoTagsTableProcessedTableManager get memoTagsRefs {
    final manager = $$MemoTagsTableTableManager(
      $_db,
      $_db.memoTags,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_memoTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> memoTagsRefs(
    Expression<bool> Function($$MemoTagsTableFilterComposer f) f,
  ) {
    final $$MemoTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.memoTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemoTagsTableFilterComposer(
            $db: $db,
            $table: $db.memoTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> memoTagsRefs<T extends Object>(
    Expression<T> Function($$MemoTagsTableAnnotationComposer a) f,
  ) {
    final $$MemoTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.memoTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemoTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.memoTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, $$TagsTableReferences),
          Tag,
          PrefetchHooks Function({bool memoTagsRefs})
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                name: name,
                key: key,
                color: color,
                createdAt: createdAt,
                changedAt: changedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String key,
                Value<int?> color = const Value.absent(),
                required DateTime createdAt,
                required DateTime changedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                name: name,
                key: key,
                color: color,
                createdAt: createdAt,
                changedAt: changedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$TagsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({memoTagsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (memoTagsRefs) db.memoTags],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (memoTagsRefs)
                    await $_getPrefetchedData<Tag, $TagsTable, MemoTag>(
                      currentTable: table,
                      referencedTable: $$TagsTableReferences._memoTagsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$TagsTableReferences(db, table, p0).memoTagsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.tagId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, $$TagsTableReferences),
      Tag,
      PrefetchHooks Function({bool memoTagsRefs})
    >;
typedef $$MemoTagsTableCreateCompanionBuilder =
    MemoTagsCompanion Function({
      required String memoUuid,
      required String tagId,
      Value<int> rowid,
    });
typedef $$MemoTagsTableUpdateCompanionBuilder =
    MemoTagsCompanion Function({
      Value<String> memoUuid,
      Value<String> tagId,
      Value<int> rowid,
    });

final class $$MemoTagsTableReferences
    extends BaseReferences<_$AppDatabase, $MemoTagsTable, MemoTag> {
  $$MemoTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MemosTable _memoUuidTable(_$AppDatabase db) =>
      db.memos.createAlias('memo_tags__memo_uuid__memos__uuid');

  $$MemosTableProcessedTableManager get memoUuid {
    final $_column = $_itemColumn<String>('memo_uuid')!;

    final manager = $$MemosTableTableManager(
      $_db,
      $_db.memos,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memoUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTable _tagIdTable(_$AppDatabase db) =>
      db.tags.createAlias('memo_tags__tag_id__tags__id');

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<String>('tag_id')!;

    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MemoTagsTableFilterComposer
    extends Composer<_$AppDatabase, $MemoTagsTable> {
  $$MemoTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MemosTableFilterComposer get memoUuid {
    final $$MemosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memoUuid,
      referencedTable: $db.memos,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemosTableFilterComposer(
            $db: $db,
            $table: $db.memos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MemoTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $MemoTagsTable> {
  $$MemoTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MemosTableOrderingComposer get memoUuid {
    final $$MemosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memoUuid,
      referencedTable: $db.memos,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemosTableOrderingComposer(
            $db: $db,
            $table: $db.memos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MemoTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemoTagsTable> {
  $$MemoTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MemosTableAnnotationComposer get memoUuid {
    final $$MemosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.memoUuid,
      referencedTable: $db.memos,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemosTableAnnotationComposer(
            $db: $db,
            $table: $db.memos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MemoTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemoTagsTable,
          MemoTag,
          $$MemoTagsTableFilterComposer,
          $$MemoTagsTableOrderingComposer,
          $$MemoTagsTableAnnotationComposer,
          $$MemoTagsTableCreateCompanionBuilder,
          $$MemoTagsTableUpdateCompanionBuilder,
          (MemoTag, $$MemoTagsTableReferences),
          MemoTag,
          PrefetchHooks Function({bool memoUuid, bool tagId})
        > {
  $$MemoTagsTableTableManager(_$AppDatabase db, $MemoTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemoTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemoTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> memoUuid = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemoTagsCompanion(
                memoUuid: memoUuid,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String memoUuid,
                required String tagId,
                Value<int> rowid = const Value.absent(),
              }) => MemoTagsCompanion.insert(
                memoUuid: memoUuid,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MemoTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({memoUuid = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (memoUuid) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.memoUuid,
                                referencedTable: $$MemoTagsTableReferences
                                    ._memoUuidTable(db),
                                referencedColumn: $$MemoTagsTableReferences
                                    ._memoUuidTable(db)
                                    .uuid,
                              )
                              as T;
                    }
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $$MemoTagsTableReferences
                                    ._tagIdTable(db),
                                referencedColumn: $$MemoTagsTableReferences
                                    ._tagIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MemoTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemoTagsTable,
      MemoTag,
      $$MemoTagsTableFilterComposer,
      $$MemoTagsTableOrderingComposer,
      $$MemoTagsTableAnnotationComposer,
      $$MemoTagsTableCreateCompanionBuilder,
      $$MemoTagsTableUpdateCompanionBuilder,
      (MemoTag, $$MemoTagsTableReferences),
      MemoTag,
      PrefetchHooks Function({bool memoUuid, bool tagId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MemosTableTableManager get memos =>
      $$MemosTableTableManager(_db, _db.memos);
  $$BlocksTableTableManager get blocks =>
      $$BlocksTableTableManager(_db, _db.blocks);
  $$SyncTombstonesTableTableManager get syncTombstones =>
      $$SyncTombstonesTableTableManager(_db, _db.syncTombstones);
  $$AttachmentSyncTableTableManager get attachmentSync =>
      $$AttachmentSyncTableTableManager(_db, _db.attachmentSync);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$MemoTagsTableTableManager get memoTags =>
      $$MemoTagsTableTableManager(_db, _db.memoTags);
}
