// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedItemsTable extends CachedItems
    with TableInfo<$CachedItemsTable, CachedItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _handoverPointMeta = const VerificationMeta(
    'handoverPoint',
  );
  @override
  late final GeneratedColumn<String> handoverPoint = GeneratedColumn<String>(
    'handover_point',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reporterIdMeta = const VerificationMeta(
    'reporterId',
  );
  @override
  late final GeneratedColumn<String> reporterId = GeneratedColumn<String>(
    'reporter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CachedItemsTable.$convertercreatedAt);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchedItemIdMeta = const VerificationMeta(
    'matchedItemId',
  );
  @override
  late final GeneratedColumn<String> matchedItemId = GeneratedColumn<String>(
    'matched_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    title,
    description,
    category,
    location,
    handoverPoint,
    imageUrl,
    reporterId,
    createdAt,
    status,
    matchedItemId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('handover_point')) {
      context.handle(
        _handoverPointMeta,
        handoverPoint.isAcceptableOrUnknown(
          data['handover_point']!,
          _handoverPointMeta,
        ),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('reporter_id')) {
      context.handle(
        _reporterIdMeta,
        reporterId.isAcceptableOrUnknown(data['reporter_id']!, _reporterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reporterIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('matched_item_id')) {
      context.handle(
        _matchedItemIdMeta,
        matchedItemId.isAcceptableOrUnknown(
          data['matched_item_id']!,
          _matchedItemIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      handoverPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}handover_point'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      reporterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reporter_id'],
      )!,
      createdAt: $CachedItemsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      matchedItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matched_item_id'],
      ),
    );
  }

  @override
  $CachedItemsTable createAlias(String alias) {
    return $CachedItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const DateTimeConverter();
}

class CachedItemRow extends DataClass implements Insertable<CachedItemRow> {
  final String id;
  final String type;
  final String title;
  final String description;
  final String category;
  final String location;
  final String? handoverPoint;
  final String? imageUrl;
  final String reporterId;
  final DateTime createdAt;
  final String status;
  final String? matchedItemId;
  const CachedItemRow({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    this.handoverPoint,
    this.imageUrl,
    required this.reporterId,
    required this.createdAt,
    required this.status,
    this.matchedItemId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    map['location'] = Variable<String>(location);
    if (!nullToAbsent || handoverPoint != null) {
      map['handover_point'] = Variable<String>(handoverPoint);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['reporter_id'] = Variable<String>(reporterId);
    {
      map['created_at'] = Variable<int>(
        $CachedItemsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || matchedItemId != null) {
      map['matched_item_id'] = Variable<String>(matchedItemId);
    }
    return map;
  }

  CachedItemsCompanion toCompanion(bool nullToAbsent) {
    return CachedItemsCompanion(
      id: Value(id),
      type: Value(type),
      title: Value(title),
      description: Value(description),
      category: Value(category),
      location: Value(location),
      handoverPoint: handoverPoint == null && nullToAbsent
          ? const Value.absent()
          : Value(handoverPoint),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      reporterId: Value(reporterId),
      createdAt: Value(createdAt),
      status: Value(status),
      matchedItemId: matchedItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedItemId),
    );
  }

  factory CachedItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedItemRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      location: serializer.fromJson<String>(json['location']),
      handoverPoint: serializer.fromJson<String?>(json['handoverPoint']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      reporterId: serializer.fromJson<String>(json['reporterId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      status: serializer.fromJson<String>(json['status']),
      matchedItemId: serializer.fromJson<String?>(json['matchedItemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'location': serializer.toJson<String>(location),
      'handoverPoint': serializer.toJson<String?>(handoverPoint),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'reporterId': serializer.toJson<String>(reporterId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'status': serializer.toJson<String>(status),
      'matchedItemId': serializer.toJson<String?>(matchedItemId),
    };
  }

  CachedItemRow copyWith({
    String? id,
    String? type,
    String? title,
    String? description,
    String? category,
    String? location,
    Value<String?> handoverPoint = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    String? reporterId,
    DateTime? createdAt,
    String? status,
    Value<String?> matchedItemId = const Value.absent(),
  }) => CachedItemRow(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category ?? this.category,
    location: location ?? this.location,
    handoverPoint: handoverPoint.present
        ? handoverPoint.value
        : this.handoverPoint,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    reporterId: reporterId ?? this.reporterId,
    createdAt: createdAt ?? this.createdAt,
    status: status ?? this.status,
    matchedItemId: matchedItemId.present
        ? matchedItemId.value
        : this.matchedItemId,
  );
  CachedItemRow copyWithCompanion(CachedItemsCompanion data) {
    return CachedItemRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      location: data.location.present ? data.location.value : this.location,
      handoverPoint: data.handoverPoint.present
          ? data.handoverPoint.value
          : this.handoverPoint,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      reporterId: data.reporterId.present
          ? data.reporterId.value
          : this.reporterId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      status: data.status.present ? data.status.value : this.status,
      matchedItemId: data.matchedItemId.present
          ? data.matchedItemId.value
          : this.matchedItemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedItemRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('location: $location, ')
          ..write('handoverPoint: $handoverPoint, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('reporterId: $reporterId, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('matchedItemId: $matchedItemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    title,
    description,
    category,
    location,
    handoverPoint,
    imageUrl,
    reporterId,
    createdAt,
    status,
    matchedItemId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedItemRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.title == this.title &&
          other.description == this.description &&
          other.category == this.category &&
          other.location == this.location &&
          other.handoverPoint == this.handoverPoint &&
          other.imageUrl == this.imageUrl &&
          other.reporterId == this.reporterId &&
          other.createdAt == this.createdAt &&
          other.status == this.status &&
          other.matchedItemId == this.matchedItemId);
}

class CachedItemsCompanion extends UpdateCompanion<CachedItemRow> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> title;
  final Value<String> description;
  final Value<String> category;
  final Value<String> location;
  final Value<String?> handoverPoint;
  final Value<String?> imageUrl;
  final Value<String> reporterId;
  final Value<DateTime> createdAt;
  final Value<String> status;
  final Value<String?> matchedItemId;
  final Value<int> rowid;
  const CachedItemsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.location = const Value.absent(),
    this.handoverPoint = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.reporterId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.status = const Value.absent(),
    this.matchedItemId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedItemsCompanion.insert({
    required String id,
    required String type,
    required String title,
    required String description,
    required String category,
    required String location,
    this.handoverPoint = const Value.absent(),
    this.imageUrl = const Value.absent(),
    required String reporterId,
    required DateTime createdAt,
    required String status,
    this.matchedItemId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       title = Value(title),
       description = Value(description),
       category = Value(category),
       location = Value(location),
       reporterId = Value(reporterId),
       createdAt = Value(createdAt),
       status = Value(status);
  static Insertable<CachedItemRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? location,
    Expression<String>? handoverPoint,
    Expression<String>? imageUrl,
    Expression<String>? reporterId,
    Expression<int>? createdAt,
    Expression<String>? status,
    Expression<String>? matchedItemId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (location != null) 'location': location,
      if (handoverPoint != null) 'handover_point': handoverPoint,
      if (imageUrl != null) 'image_url': imageUrl,
      if (reporterId != null) 'reporter_id': reporterId,
      if (createdAt != null) 'created_at': createdAt,
      if (status != null) 'status': status,
      if (matchedItemId != null) 'matched_item_id': matchedItemId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? title,
    Value<String>? description,
    Value<String>? category,
    Value<String>? location,
    Value<String?>? handoverPoint,
    Value<String?>? imageUrl,
    Value<String>? reporterId,
    Value<DateTime>? createdAt,
    Value<String>? status,
    Value<String?>? matchedItemId,
    Value<int>? rowid,
  }) {
    return CachedItemsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      handoverPoint: handoverPoint ?? this.handoverPoint,
      imageUrl: imageUrl ?? this.imageUrl,
      reporterId: reporterId ?? this.reporterId,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      matchedItemId: matchedItemId ?? this.matchedItemId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (handoverPoint.present) {
      map['handover_point'] = Variable<String>(handoverPoint.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (reporterId.present) {
      map['reporter_id'] = Variable<String>(reporterId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $CachedItemsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (matchedItemId.present) {
      map['matched_item_id'] = Variable<String>(matchedItemId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedItemsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('location: $location, ')
          ..write('handoverPoint: $handoverPoint, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('reporterId: $reporterId, ')
          ..write('createdAt: $createdAt, ')
          ..write('status: $status, ')
          ..write('matchedItemId: $matchedItemId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReportDraftsTable extends ReportDrafts
    with TableInfo<$ReportDraftsTable, ReportDraftRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReportDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reportTypeMeta = const VerificationMeta(
    'reportType',
  );
  @override
  late final GeneratedColumn<String> reportType = GeneratedColumn<String>(
    'report_type',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _handoverPointMeta = const VerificationMeta(
    'handoverPoint',
  );
  @override
  late final GeneratedColumn<String> handoverPoint = GeneratedColumn<String>(
    'handover_point',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matchedItemIdMeta = const VerificationMeta(
    'matchedItemId',
  );
  @override
  late final GeneratedColumn<String> matchedItemId = GeneratedColumn<String>(
    'matched_item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    reportType,
    title,
    description,
    category,
    location,
    handoverPoint,
    imagePath,
    matchedItemId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'report_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReportDraftRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('report_type')) {
      context.handle(
        _reportTypeMeta,
        reportType.isAcceptableOrUnknown(data['report_type']!, _reportTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_reportTypeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('handover_point')) {
      context.handle(
        _handoverPointMeta,
        handoverPoint.isAcceptableOrUnknown(
          data['handover_point']!,
          _handoverPointMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_handoverPointMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('matched_item_id')) {
      context.handle(
        _matchedItemIdMeta,
        matchedItemId.isAcceptableOrUnknown(
          data['matched_item_id']!,
          _matchedItemIdMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReportDraftRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReportDraftRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      reportType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}report_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      handoverPoint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}handover_point'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      matchedItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matched_item_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReportDraftsTable createAlias(String alias) {
    return $ReportDraftsTable(attachedDatabase, alias);
  }
}

class ReportDraftRow extends DataClass implements Insertable<ReportDraftRow> {
  final String id;
  final String reportType;
  final String title;
  final String description;
  final String? category;
  final String location;
  final String handoverPoint;
  final String? imagePath;
  final String? matchedItemId;
  final int updatedAt;
  const ReportDraftRow({
    required this.id,
    required this.reportType,
    required this.title,
    required this.description,
    this.category,
    required this.location,
    required this.handoverPoint,
    this.imagePath,
    this.matchedItemId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['report_type'] = Variable<String>(reportType);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['location'] = Variable<String>(location);
    map['handover_point'] = Variable<String>(handoverPoint);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    if (!nullToAbsent || matchedItemId != null) {
      map['matched_item_id'] = Variable<String>(matchedItemId);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ReportDraftsCompanion toCompanion(bool nullToAbsent) {
    return ReportDraftsCompanion(
      id: Value(id),
      reportType: Value(reportType),
      title: Value(title),
      description: Value(description),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      location: Value(location),
      handoverPoint: Value(handoverPoint),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      matchedItemId: matchedItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedItemId),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReportDraftRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReportDraftRow(
      id: serializer.fromJson<String>(json['id']),
      reportType: serializer.fromJson<String>(json['reportType']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String?>(json['category']),
      location: serializer.fromJson<String>(json['location']),
      handoverPoint: serializer.fromJson<String>(json['handoverPoint']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      matchedItemId: serializer.fromJson<String?>(json['matchedItemId']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'reportType': serializer.toJson<String>(reportType),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String?>(category),
      'location': serializer.toJson<String>(location),
      'handoverPoint': serializer.toJson<String>(handoverPoint),
      'imagePath': serializer.toJson<String?>(imagePath),
      'matchedItemId': serializer.toJson<String?>(matchedItemId),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ReportDraftRow copyWith({
    String? id,
    String? reportType,
    String? title,
    String? description,
    Value<String?> category = const Value.absent(),
    String? location,
    String? handoverPoint,
    Value<String?> imagePath = const Value.absent(),
    Value<String?> matchedItemId = const Value.absent(),
    int? updatedAt,
  }) => ReportDraftRow(
    id: id ?? this.id,
    reportType: reportType ?? this.reportType,
    title: title ?? this.title,
    description: description ?? this.description,
    category: category.present ? category.value : this.category,
    location: location ?? this.location,
    handoverPoint: handoverPoint ?? this.handoverPoint,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    matchedItemId: matchedItemId.present
        ? matchedItemId.value
        : this.matchedItemId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReportDraftRow copyWithCompanion(ReportDraftsCompanion data) {
    return ReportDraftRow(
      id: data.id.present ? data.id.value : this.id,
      reportType: data.reportType.present
          ? data.reportType.value
          : this.reportType,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      location: data.location.present ? data.location.value : this.location,
      handoverPoint: data.handoverPoint.present
          ? data.handoverPoint.value
          : this.handoverPoint,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      matchedItemId: data.matchedItemId.present
          ? data.matchedItemId.value
          : this.matchedItemId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReportDraftRow(')
          ..write('id: $id, ')
          ..write('reportType: $reportType, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('location: $location, ')
          ..write('handoverPoint: $handoverPoint, ')
          ..write('imagePath: $imagePath, ')
          ..write('matchedItemId: $matchedItemId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    reportType,
    title,
    description,
    category,
    location,
    handoverPoint,
    imagePath,
    matchedItemId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReportDraftRow &&
          other.id == this.id &&
          other.reportType == this.reportType &&
          other.title == this.title &&
          other.description == this.description &&
          other.category == this.category &&
          other.location == this.location &&
          other.handoverPoint == this.handoverPoint &&
          other.imagePath == this.imagePath &&
          other.matchedItemId == this.matchedItemId &&
          other.updatedAt == this.updatedAt);
}

class ReportDraftsCompanion extends UpdateCompanion<ReportDraftRow> {
  final Value<String> id;
  final Value<String> reportType;
  final Value<String> title;
  final Value<String> description;
  final Value<String?> category;
  final Value<String> location;
  final Value<String> handoverPoint;
  final Value<String?> imagePath;
  final Value<String?> matchedItemId;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ReportDraftsCompanion({
    this.id = const Value.absent(),
    this.reportType = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.location = const Value.absent(),
    this.handoverPoint = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.matchedItemId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReportDraftsCompanion.insert({
    required String id,
    required String reportType,
    required String title,
    required String description,
    this.category = const Value.absent(),
    required String location,
    required String handoverPoint,
    this.imagePath = const Value.absent(),
    this.matchedItemId = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       reportType = Value(reportType),
       title = Value(title),
       description = Value(description),
       location = Value(location),
       handoverPoint = Value(handoverPoint),
       updatedAt = Value(updatedAt);
  static Insertable<ReportDraftRow> custom({
    Expression<String>? id,
    Expression<String>? reportType,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? location,
    Expression<String>? handoverPoint,
    Expression<String>? imagePath,
    Expression<String>? matchedItemId,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (reportType != null) 'report_type': reportType,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (location != null) 'location': location,
      if (handoverPoint != null) 'handover_point': handoverPoint,
      if (imagePath != null) 'image_path': imagePath,
      if (matchedItemId != null) 'matched_item_id': matchedItemId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReportDraftsCompanion copyWith({
    Value<String>? id,
    Value<String>? reportType,
    Value<String>? title,
    Value<String>? description,
    Value<String?>? category,
    Value<String>? location,
    Value<String>? handoverPoint,
    Value<String?>? imagePath,
    Value<String?>? matchedItemId,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReportDraftsCompanion(
      id: id ?? this.id,
      reportType: reportType ?? this.reportType,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      handoverPoint: handoverPoint ?? this.handoverPoint,
      imagePath: imagePath ?? this.imagePath,
      matchedItemId: matchedItemId ?? this.matchedItemId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (reportType.present) {
      map['report_type'] = Variable<String>(reportType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (handoverPoint.present) {
      map['handover_point'] = Variable<String>(handoverPoint.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (matchedItemId.present) {
      map['matched_item_id'] = Variable<String>(matchedItemId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReportDraftsCompanion(')
          ..write('id: $id, ')
          ..write('reportType: $reportType, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('location: $location, ')
          ..write('handoverPoint: $handoverPoint, ')
          ..write('imagePath: $imagePath, ')
          ..write('matchedItemId: $matchedItemId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedItemsTable cachedItems = $CachedItemsTable(this);
  late final $ReportDraftsTable reportDrafts = $ReportDraftsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedItems,
    reportDrafts,
  ];
}

typedef $$CachedItemsTableCreateCompanionBuilder =
    CachedItemsCompanion Function({
      required String id,
      required String type,
      required String title,
      required String description,
      required String category,
      required String location,
      Value<String?> handoverPoint,
      Value<String?> imageUrl,
      required String reporterId,
      required DateTime createdAt,
      required String status,
      Value<String?> matchedItemId,
      Value<int> rowid,
    });
typedef $$CachedItemsTableUpdateCompanionBuilder =
    CachedItemsCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<String> title,
      Value<String> description,
      Value<String> category,
      Value<String> location,
      Value<String?> handoverPoint,
      Value<String?> imageUrl,
      Value<String> reporterId,
      Value<DateTime> createdAt,
      Value<String> status,
      Value<String?> matchedItemId,
      Value<int> rowid,
    });

class $$CachedItemsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedItemsTable> {
  $$CachedItemsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get handoverPoint => $composableBuilder(
    column: $table.handoverPoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reporterId => $composableBuilder(
    column: $table.reporterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchedItemId => $composableBuilder(
    column: $table.matchedItemId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedItemsTable> {
  $$CachedItemsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get handoverPoint => $composableBuilder(
    column: $table.handoverPoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reporterId => $composableBuilder(
    column: $table.reporterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchedItemId => $composableBuilder(
    column: $table.matchedItemId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedItemsTable> {
  $$CachedItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get handoverPoint => $composableBuilder(
    column: $table.handoverPoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get reporterId => $composableBuilder(
    column: $table.reporterId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get matchedItemId => $composableBuilder(
    column: $table.matchedItemId,
    builder: (column) => column,
  );
}

class $$CachedItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedItemsTable,
          CachedItemRow,
          $$CachedItemsTableFilterComposer,
          $$CachedItemsTableOrderingComposer,
          $$CachedItemsTableAnnotationComposer,
          $$CachedItemsTableCreateCompanionBuilder,
          $$CachedItemsTableUpdateCompanionBuilder,
          (
            CachedItemRow,
            BaseReferences<_$AppDatabase, $CachedItemsTable, CachedItemRow>,
          ),
          CachedItemRow,
          PrefetchHooks Function()
        > {
  $$CachedItemsTableTableManager(_$AppDatabase db, $CachedItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String?> handoverPoint = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String> reporterId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> matchedItemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedItemsCompanion(
                id: id,
                type: type,
                title: title,
                description: description,
                category: category,
                location: location,
                handoverPoint: handoverPoint,
                imageUrl: imageUrl,
                reporterId: reporterId,
                createdAt: createdAt,
                status: status,
                matchedItemId: matchedItemId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required String title,
                required String description,
                required String category,
                required String location,
                Value<String?> handoverPoint = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                required String reporterId,
                required DateTime createdAt,
                required String status,
                Value<String?> matchedItemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedItemsCompanion.insert(
                id: id,
                type: type,
                title: title,
                description: description,
                category: category,
                location: location,
                handoverPoint: handoverPoint,
                imageUrl: imageUrl,
                reporterId: reporterId,
                createdAt: createdAt,
                status: status,
                matchedItemId: matchedItemId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedItemsTable, CachedItemRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedItemsTable,
                    CachedItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedItemsTable,
      CachedItemRow,
      $$CachedItemsTableFilterComposer,
      $$CachedItemsTableOrderingComposer,
      $$CachedItemsTableAnnotationComposer,
      $$CachedItemsTableCreateCompanionBuilder,
      $$CachedItemsTableUpdateCompanionBuilder,
      (
        CachedItemRow,
        BaseReferences<_$AppDatabase, $CachedItemsTable, CachedItemRow>,
      ),
      CachedItemRow,
      PrefetchHooks Function()
    >;
typedef $$ReportDraftsTableCreateCompanionBuilder =
    ReportDraftsCompanion Function({
      required String id,
      required String reportType,
      required String title,
      required String description,
      Value<String?> category,
      required String location,
      required String handoverPoint,
      Value<String?> imagePath,
      Value<String?> matchedItemId,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$ReportDraftsTableUpdateCompanionBuilder =
    ReportDraftsCompanion Function({
      Value<String> id,
      Value<String> reportType,
      Value<String> title,
      Value<String> description,
      Value<String?> category,
      Value<String> location,
      Value<String> handoverPoint,
      Value<String?> imagePath,
      Value<String?> matchedItemId,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$ReportDraftsTableFilterComposer
    extends Composer<_$AppDatabase, $ReportDraftsTable> {
  $$ReportDraftsTableFilterComposer({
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

  ColumnFilters<String> get reportType => $composableBuilder(
    column: $table.reportType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get handoverPoint => $composableBuilder(
    column: $table.handoverPoint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchedItemId => $composableBuilder(
    column: $table.matchedItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReportDraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReportDraftsTable> {
  $$ReportDraftsTableOrderingComposer({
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

  ColumnOrderings<String> get reportType => $composableBuilder(
    column: $table.reportType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get handoverPoint => $composableBuilder(
    column: $table.handoverPoint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchedItemId => $composableBuilder(
    column: $table.matchedItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReportDraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReportDraftsTable> {
  $$ReportDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get reportType => $composableBuilder(
    column: $table.reportType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get handoverPoint => $composableBuilder(
    column: $table.handoverPoint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get matchedItemId => $composableBuilder(
    column: $table.matchedItemId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReportDraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReportDraftsTable,
          ReportDraftRow,
          $$ReportDraftsTableFilterComposer,
          $$ReportDraftsTableOrderingComposer,
          $$ReportDraftsTableAnnotationComposer,
          $$ReportDraftsTableCreateCompanionBuilder,
          $$ReportDraftsTableUpdateCompanionBuilder,
          (
            ReportDraftRow,
            BaseReferences<_$AppDatabase, $ReportDraftsTable, ReportDraftRow>,
          ),
          ReportDraftRow,
          PrefetchHooks Function()
        > {
  $$ReportDraftsTableTableManager(_$AppDatabase db, $ReportDraftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReportDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReportDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReportDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> reportType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> handoverPoint = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String?> matchedItemId = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReportDraftsCompanion(
                id: id,
                reportType: reportType,
                title: title,
                description: description,
                category: category,
                location: location,
                handoverPoint: handoverPoint,
                imagePath: imagePath,
                matchedItemId: matchedItemId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String reportType,
                required String title,
                required String description,
                Value<String?> category = const Value.absent(),
                required String location,
                required String handoverPoint,
                Value<String?> imagePath = const Value.absent(),
                Value<String?> matchedItemId = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReportDraftsCompanion.insert(
                id: id,
                reportType: reportType,
                title: title,
                description: description,
                category: category,
                location: location,
                handoverPoint: handoverPoint,
                imagePath: imagePath,
                matchedItemId: matchedItemId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReportDraftsTable, ReportDraftRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReportDraftsTable,
                    ReportDraftRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReportDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReportDraftsTable,
      ReportDraftRow,
      $$ReportDraftsTableFilterComposer,
      $$ReportDraftsTableOrderingComposer,
      $$ReportDraftsTableAnnotationComposer,
      $$ReportDraftsTableCreateCompanionBuilder,
      $$ReportDraftsTableUpdateCompanionBuilder,
      (
        ReportDraftRow,
        BaseReferences<_$AppDatabase, $ReportDraftsTable, ReportDraftRow>,
      ),
      ReportDraftRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedItemsTableTableManager get cachedItems =>
      $$CachedItemsTableTableManager(_db, _db.cachedItems);
  $$ReportDraftsTableTableManager get reportDrafts =>
      $$ReportDraftsTableTableManager(_db, _db.reportDrafts);
}
