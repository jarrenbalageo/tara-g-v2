// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CacheEntriesTable extends CacheEntries
    with TableInfo<$CacheEntriesTable, CacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<String> fetchedAt = GeneratedColumn<String>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cacheKey, payload, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CacheEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  CacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CacheEntry(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CacheEntriesTable createAlias(String alias) {
    return $CacheEntriesTable(attachedDatabase, alias);
  }
}

class CacheEntry extends DataClass implements Insertable<CacheEntry> {
  final String cacheKey;
  final String payload;
  final String fetchedAt;
  const CacheEntry({
    required this.cacheKey,
    required this.payload,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<String>(fetchedAt);
    return map;
  }

  CacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return CacheEntriesCompanion(
      cacheKey: Value(cacheKey),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CacheEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CacheEntry(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<String>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<String>(fetchedAt),
    };
  }

  CacheEntry copyWith({String? cacheKey, String? payload, String? fetchedAt}) =>
      CacheEntry(
        cacheKey: cacheKey ?? this.cacheKey,
        payload: payload ?? this.payload,
        fetchedAt: fetchedAt ?? this.fetchedAt,
      );
  CacheEntry copyWithCompanion(CacheEntriesCompanion data) {
    return CacheEntry(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CacheEntry(')
          ..write('cacheKey: $cacheKey, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cacheKey, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CacheEntry &&
          other.cacheKey == this.cacheKey &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class CacheEntriesCompanion extends UpdateCompanion<CacheEntry> {
  final Value<String> cacheKey;
  final Value<String> payload;
  final Value<String> fetchedAt;
  final Value<int> rowid;
  const CacheEntriesCompanion({
    this.cacheKey = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CacheEntriesCompanion.insert({
    required String cacheKey,
    required String payload,
    required String fetchedAt,
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       payload = Value(payload),
       fetchedAt = Value(fetchedAt);
  static Insertable<CacheEntry> custom({
    Expression<String>? cacheKey,
    Expression<String>? payload,
    Expression<String>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CacheEntriesCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? payload,
    Value<String>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CacheEntriesCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<String>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CacheEntriesCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedDestinationsTable extends CachedDestinations
    with TableInfo<$CachedDestinationsTable, CachedDestination> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedDestinationsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elevationMMeta = const VerificationMeta(
    'elevationM',
  );
  @override
  late final GeneratedColumn<int> elevationM = GeneratedColumn<int>(
    'elevation_m',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _claimRadiusMMeta = const VerificationMeta(
    'claimRadiusM',
  );
  @override
  late final GeneratedColumn<int> claimRadiusM = GeneratedColumn<int>(
    'claim_radius_m',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accessStatusMeta = const VerificationMeta(
    'accessStatus',
  );
  @override
  late final GeneratedColumn<String> accessStatus = GeneratedColumn<String>(
    'access_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unknown'),
  );
  static const VerificationMeta _accessStatusCheckedAtMeta =
      const VerificationMeta('accessStatusCheckedAt');
  @override
  late final GeneratedColumn<String> accessStatusCheckedAt =
      GeneratedColumn<String>(
        'access_status_checked_at',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<String> fetchedAt = GeneratedColumn<String>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    category,
    difficulty,
    region,
    latitude,
    longitude,
    elevationM,
    claimRadiusM,
    accessStatus,
    accessStatusCheckedAt,
    payload,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_destinations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedDestination> instance, {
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
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    } else if (isInserting) {
      context.missing(_difficultyMeta);
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    } else if (isInserting) {
      context.missing(_regionMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('elevation_m')) {
      context.handle(
        _elevationMMeta,
        elevationM.isAcceptableOrUnknown(data['elevation_m']!, _elevationMMeta),
      );
    }
    if (data.containsKey('claim_radius_m')) {
      context.handle(
        _claimRadiusMMeta,
        claimRadiusM.isAcceptableOrUnknown(
          data['claim_radius_m']!,
          _claimRadiusMMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_claimRadiusMMeta);
    }
    if (data.containsKey('access_status')) {
      context.handle(
        _accessStatusMeta,
        accessStatus.isAcceptableOrUnknown(
          data['access_status']!,
          _accessStatusMeta,
        ),
      );
    }
    if (data.containsKey('access_status_checked_at')) {
      context.handle(
        _accessStatusCheckedAtMeta,
        accessStatusCheckedAt.isAcceptableOrUnknown(
          data['access_status_checked_at']!,
          _accessStatusCheckedAtMeta,
        ),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedDestination map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedDestination(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      elevationM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elevation_m'],
      ),
      claimRadiusM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}claim_radius_m'],
      )!,
      accessStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_status'],
      )!,
      accessStatusCheckedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_status_checked_at'],
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CachedDestinationsTable createAlias(String alias) {
    return $CachedDestinationsTable(attachedDatabase, alias);
  }
}

class CachedDestination extends DataClass
    implements Insertable<CachedDestination> {
  final String id;
  final String name;
  final String category;
  final String difficulty;
  final String region;
  final double latitude;
  final double longitude;
  final int? elevationM;
  final int claimRadiusM;
  final String accessStatus;
  final String? accessStatusCheckedAt;
  final String payload;
  final String fetchedAt;
  const CachedDestination({
    required this.id,
    required this.name,
    required this.category,
    required this.difficulty,
    required this.region,
    required this.latitude,
    required this.longitude,
    this.elevationM,
    required this.claimRadiusM,
    required this.accessStatus,
    this.accessStatusCheckedAt,
    required this.payload,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    map['difficulty'] = Variable<String>(difficulty);
    map['region'] = Variable<String>(region);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    if (!nullToAbsent || elevationM != null) {
      map['elevation_m'] = Variable<int>(elevationM);
    }
    map['claim_radius_m'] = Variable<int>(claimRadiusM);
    map['access_status'] = Variable<String>(accessStatus);
    if (!nullToAbsent || accessStatusCheckedAt != null) {
      map['access_status_checked_at'] = Variable<String>(accessStatusCheckedAt);
    }
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<String>(fetchedAt);
    return map;
  }

  CachedDestinationsCompanion toCompanion(bool nullToAbsent) {
    return CachedDestinationsCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      difficulty: Value(difficulty),
      region: Value(region),
      latitude: Value(latitude),
      longitude: Value(longitude),
      elevationM: elevationM == null && nullToAbsent
          ? const Value.absent()
          : Value(elevationM),
      claimRadiusM: Value(claimRadiusM),
      accessStatus: Value(accessStatus),
      accessStatusCheckedAt: accessStatusCheckedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(accessStatusCheckedAt),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedDestination.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedDestination(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      region: serializer.fromJson<String>(json['region']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      elevationM: serializer.fromJson<int?>(json['elevationM']),
      claimRadiusM: serializer.fromJson<int>(json['claimRadiusM']),
      accessStatus: serializer.fromJson<String>(json['accessStatus']),
      accessStatusCheckedAt: serializer.fromJson<String?>(
        json['accessStatusCheckedAt'],
      ),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<String>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'difficulty': serializer.toJson<String>(difficulty),
      'region': serializer.toJson<String>(region),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'elevationM': serializer.toJson<int?>(elevationM),
      'claimRadiusM': serializer.toJson<int>(claimRadiusM),
      'accessStatus': serializer.toJson<String>(accessStatus),
      'accessStatusCheckedAt': serializer.toJson<String?>(
        accessStatusCheckedAt,
      ),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<String>(fetchedAt),
    };
  }

  CachedDestination copyWith({
    String? id,
    String? name,
    String? category,
    String? difficulty,
    String? region,
    double? latitude,
    double? longitude,
    Value<int?> elevationM = const Value.absent(),
    int? claimRadiusM,
    String? accessStatus,
    Value<String?> accessStatusCheckedAt = const Value.absent(),
    String? payload,
    String? fetchedAt,
  }) => CachedDestination(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    difficulty: difficulty ?? this.difficulty,
    region: region ?? this.region,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    elevationM: elevationM.present ? elevationM.value : this.elevationM,
    claimRadiusM: claimRadiusM ?? this.claimRadiusM,
    accessStatus: accessStatus ?? this.accessStatus,
    accessStatusCheckedAt: accessStatusCheckedAt.present
        ? accessStatusCheckedAt.value
        : this.accessStatusCheckedAt,
    payload: payload ?? this.payload,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CachedDestination copyWithCompanion(CachedDestinationsCompanion data) {
    return CachedDestination(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      region: data.region.present ? data.region.value : this.region,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      elevationM: data.elevationM.present
          ? data.elevationM.value
          : this.elevationM,
      claimRadiusM: data.claimRadiusM.present
          ? data.claimRadiusM.value
          : this.claimRadiusM,
      accessStatus: data.accessStatus.present
          ? data.accessStatus.value
          : this.accessStatus,
      accessStatusCheckedAt: data.accessStatusCheckedAt.present
          ? data.accessStatusCheckedAt.value
          : this.accessStatusCheckedAt,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedDestination(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('difficulty: $difficulty, ')
          ..write('region: $region, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('elevationM: $elevationM, ')
          ..write('claimRadiusM: $claimRadiusM, ')
          ..write('accessStatus: $accessStatus, ')
          ..write('accessStatusCheckedAt: $accessStatusCheckedAt, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    difficulty,
    region,
    latitude,
    longitude,
    elevationM,
    claimRadiusM,
    accessStatus,
    accessStatusCheckedAt,
    payload,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedDestination &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.difficulty == this.difficulty &&
          other.region == this.region &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.elevationM == this.elevationM &&
          other.claimRadiusM == this.claimRadiusM &&
          other.accessStatus == this.accessStatus &&
          other.accessStatusCheckedAt == this.accessStatusCheckedAt &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class CachedDestinationsCompanion extends UpdateCompanion<CachedDestination> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> category;
  final Value<String> difficulty;
  final Value<String> region;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<int?> elevationM;
  final Value<int> claimRadiusM;
  final Value<String> accessStatus;
  final Value<String?> accessStatusCheckedAt;
  final Value<String> payload;
  final Value<String> fetchedAt;
  final Value<int> rowid;
  const CachedDestinationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.region = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.elevationM = const Value.absent(),
    this.claimRadiusM = const Value.absent(),
    this.accessStatus = const Value.absent(),
    this.accessStatusCheckedAt = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedDestinationsCompanion.insert({
    required String id,
    required String name,
    required String category,
    required String difficulty,
    required String region,
    required double latitude,
    required double longitude,
    this.elevationM = const Value.absent(),
    required int claimRadiusM,
    this.accessStatus = const Value.absent(),
    this.accessStatusCheckedAt = const Value.absent(),
    required String payload,
    required String fetchedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       category = Value(category),
       difficulty = Value(difficulty),
       region = Value(region),
       latitude = Value(latitude),
       longitude = Value(longitude),
       claimRadiusM = Value(claimRadiusM),
       payload = Value(payload),
       fetchedAt = Value(fetchedAt);
  static Insertable<CachedDestination> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? difficulty,
    Expression<String>? region,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? elevationM,
    Expression<int>? claimRadiusM,
    Expression<String>? accessStatus,
    Expression<String>? accessStatusCheckedAt,
    Expression<String>? payload,
    Expression<String>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (difficulty != null) 'difficulty': difficulty,
      if (region != null) 'region': region,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (elevationM != null) 'elevation_m': elevationM,
      if (claimRadiusM != null) 'claim_radius_m': claimRadiusM,
      if (accessStatus != null) 'access_status': accessStatus,
      if (accessStatusCheckedAt != null)
        'access_status_checked_at': accessStatusCheckedAt,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedDestinationsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? category,
    Value<String>? difficulty,
    Value<String>? region,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<int?>? elevationM,
    Value<int>? claimRadiusM,
    Value<String>? accessStatus,
    Value<String?>? accessStatusCheckedAt,
    Value<String>? payload,
    Value<String>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CachedDestinationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      region: region ?? this.region,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      elevationM: elevationM ?? this.elevationM,
      claimRadiusM: claimRadiusM ?? this.claimRadiusM,
      accessStatus: accessStatus ?? this.accessStatus,
      accessStatusCheckedAt:
          accessStatusCheckedAt ?? this.accessStatusCheckedAt,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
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
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (elevationM.present) {
      map['elevation_m'] = Variable<int>(elevationM.value);
    }
    if (claimRadiusM.present) {
      map['claim_radius_m'] = Variable<int>(claimRadiusM.value);
    }
    if (accessStatus.present) {
      map['access_status'] = Variable<String>(accessStatus.value);
    }
    if (accessStatusCheckedAt.present) {
      map['access_status_checked_at'] = Variable<String>(
        accessStatusCheckedAt.value,
      );
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<String>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedDestinationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('difficulty: $difficulty, ')
          ..write('region: $region, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('elevationM: $elevationM, ')
          ..write('claimRadiusM: $claimRadiusM, ')
          ..write('accessStatus: $accessStatus, ')
          ..write('accessStatusCheckedAt: $accessStatusCheckedAt, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedCheckinsTable extends CachedCheckins
    with TableInfo<$CachedCheckinsTable, CachedCheckin> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCheckinsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _destinationIdMeta = const VerificationMeta(
    'destinationId',
  );
  @override
  late final GeneratedColumn<String> destinationId = GeneratedColumn<String>(
    'destination_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String> verificationStatus =
      GeneratedColumn<String>(
        'verification_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<String> loggedAt = GeneratedColumn<String>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _awardedPointsMeta = const VerificationMeta(
    'awardedPoints',
  );
  @override
  late final GeneratedColumn<int> awardedPoints = GeneratedColumn<int>(
    'awarded_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _synchronizedMeta = const VerificationMeta(
    'synchronized',
  );
  @override
  late final GeneratedColumn<int> synchronized = GeneratedColumn<int>(
    'synchronized',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _uploadStateMeta = const VerificationMeta(
    'uploadState',
  );
  @override
  late final GeneratedColumn<String> uploadState = GeneratedColumn<String>(
    'upload_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    destinationId,
    method,
    verificationStatus,
    loggedAt,
    awardedPoints,
    synchronized,
    uploadState,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_checkins';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedCheckin> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('destination_id')) {
      context.handle(
        _destinationIdMeta,
        destinationId.isAcceptableOrUnknown(
          data['destination_id']!,
          _destinationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationIdMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('verification_status')) {
      context.handle(
        _verificationStatusMeta,
        verificationStatus.isAcceptableOrUnknown(
          data['verification_status']!,
          _verificationStatusMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificationStatusMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    if (data.containsKey('awarded_points')) {
      context.handle(
        _awardedPointsMeta,
        awardedPoints.isAcceptableOrUnknown(
          data['awarded_points']!,
          _awardedPointsMeta,
        ),
      );
    }
    if (data.containsKey('synchronized')) {
      context.handle(
        _synchronizedMeta,
        synchronized.isAcceptableOrUnknown(
          data['synchronized']!,
          _synchronizedMeta,
        ),
      );
    }
    if (data.containsKey('upload_state')) {
      context.handle(
        _uploadStateMeta,
        uploadState.isAcceptableOrUnknown(
          data['upload_state']!,
          _uploadStateMeta,
        ),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedCheckin map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedCheckin(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      destinationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_id'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      verificationStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_status'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logged_at'],
      )!,
      awardedPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}awarded_points'],
      )!,
      synchronized: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synchronized'],
      )!,
      uploadState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_state'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $CachedCheckinsTable createAlias(String alias) {
    return $CachedCheckinsTable(attachedDatabase, alias);
  }
}

class CachedCheckin extends DataClass implements Insertable<CachedCheckin> {
  final String id;
  final String? userId;
  final String destinationId;
  final String method;
  final String verificationStatus;
  final String loggedAt;
  final int awardedPoints;
  final int synchronized;
  final String uploadState;
  final String payload;
  const CachedCheckin({
    required this.id,
    this.userId,
    required this.destinationId,
    required this.method,
    required this.verificationStatus,
    required this.loggedAt,
    required this.awardedPoints,
    required this.synchronized,
    required this.uploadState,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['destination_id'] = Variable<String>(destinationId);
    map['method'] = Variable<String>(method);
    map['verification_status'] = Variable<String>(verificationStatus);
    map['logged_at'] = Variable<String>(loggedAt);
    map['awarded_points'] = Variable<int>(awardedPoints);
    map['synchronized'] = Variable<int>(synchronized);
    map['upload_state'] = Variable<String>(uploadState);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CachedCheckinsCompanion toCompanion(bool nullToAbsent) {
    return CachedCheckinsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      destinationId: Value(destinationId),
      method: Value(method),
      verificationStatus: Value(verificationStatus),
      loggedAt: Value(loggedAt),
      awardedPoints: Value(awardedPoints),
      synchronized: Value(synchronized),
      uploadState: Value(uploadState),
      payload: Value(payload),
    );
  }

  factory CachedCheckin.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedCheckin(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      destinationId: serializer.fromJson<String>(json['destinationId']),
      method: serializer.fromJson<String>(json['method']),
      verificationStatus: serializer.fromJson<String>(
        json['verificationStatus'],
      ),
      loggedAt: serializer.fromJson<String>(json['loggedAt']),
      awardedPoints: serializer.fromJson<int>(json['awardedPoints']),
      synchronized: serializer.fromJson<int>(json['synchronized']),
      uploadState: serializer.fromJson<String>(json['uploadState']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'destinationId': serializer.toJson<String>(destinationId),
      'method': serializer.toJson<String>(method),
      'verificationStatus': serializer.toJson<String>(verificationStatus),
      'loggedAt': serializer.toJson<String>(loggedAt),
      'awardedPoints': serializer.toJson<int>(awardedPoints),
      'synchronized': serializer.toJson<int>(synchronized),
      'uploadState': serializer.toJson<String>(uploadState),
      'payload': serializer.toJson<String>(payload),
    };
  }

  CachedCheckin copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? destinationId,
    String? method,
    String? verificationStatus,
    String? loggedAt,
    int? awardedPoints,
    int? synchronized,
    String? uploadState,
    String? payload,
  }) => CachedCheckin(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    destinationId: destinationId ?? this.destinationId,
    method: method ?? this.method,
    verificationStatus: verificationStatus ?? this.verificationStatus,
    loggedAt: loggedAt ?? this.loggedAt,
    awardedPoints: awardedPoints ?? this.awardedPoints,
    synchronized: synchronized ?? this.synchronized,
    uploadState: uploadState ?? this.uploadState,
    payload: payload ?? this.payload,
  );
  CachedCheckin copyWithCompanion(CachedCheckinsCompanion data) {
    return CachedCheckin(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      destinationId: data.destinationId.present
          ? data.destinationId.value
          : this.destinationId,
      method: data.method.present ? data.method.value : this.method,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      awardedPoints: data.awardedPoints.present
          ? data.awardedPoints.value
          : this.awardedPoints,
      synchronized: data.synchronized.present
          ? data.synchronized.value
          : this.synchronized,
      uploadState: data.uploadState.present
          ? data.uploadState.value
          : this.uploadState,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedCheckin(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('destinationId: $destinationId, ')
          ..write('method: $method, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('awardedPoints: $awardedPoints, ')
          ..write('synchronized: $synchronized, ')
          ..write('uploadState: $uploadState, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    destinationId,
    method,
    verificationStatus,
    loggedAt,
    awardedPoints,
    synchronized,
    uploadState,
    payload,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedCheckin &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.destinationId == this.destinationId &&
          other.method == this.method &&
          other.verificationStatus == this.verificationStatus &&
          other.loggedAt == this.loggedAt &&
          other.awardedPoints == this.awardedPoints &&
          other.synchronized == this.synchronized &&
          other.uploadState == this.uploadState &&
          other.payload == this.payload);
}

class CachedCheckinsCompanion extends UpdateCompanion<CachedCheckin> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> destinationId;
  final Value<String> method;
  final Value<String> verificationStatus;
  final Value<String> loggedAt;
  final Value<int> awardedPoints;
  final Value<int> synchronized;
  final Value<String> uploadState;
  final Value<String> payload;
  final Value<int> rowid;
  const CachedCheckinsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.destinationId = const Value.absent(),
    this.method = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.awardedPoints = const Value.absent(),
    this.synchronized = const Value.absent(),
    this.uploadState = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedCheckinsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String destinationId,
    required String method,
    required String verificationStatus,
    required String loggedAt,
    this.awardedPoints = const Value.absent(),
    this.synchronized = const Value.absent(),
    this.uploadState = const Value.absent(),
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       destinationId = Value(destinationId),
       method = Value(method),
       verificationStatus = Value(verificationStatus),
       loggedAt = Value(loggedAt),
       payload = Value(payload);
  static Insertable<CachedCheckin> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? destinationId,
    Expression<String>? method,
    Expression<String>? verificationStatus,
    Expression<String>? loggedAt,
    Expression<int>? awardedPoints,
    Expression<int>? synchronized,
    Expression<String>? uploadState,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (destinationId != null) 'destination_id': destinationId,
      if (method != null) 'method': method,
      if (verificationStatus != null) 'verification_status': verificationStatus,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (awardedPoints != null) 'awarded_points': awardedPoints,
      if (synchronized != null) 'synchronized': synchronized,
      if (uploadState != null) 'upload_state': uploadState,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedCheckinsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? destinationId,
    Value<String>? method,
    Value<String>? verificationStatus,
    Value<String>? loggedAt,
    Value<int>? awardedPoints,
    Value<int>? synchronized,
    Value<String>? uploadState,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CachedCheckinsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      destinationId: destinationId ?? this.destinationId,
      method: method ?? this.method,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      loggedAt: loggedAt ?? this.loggedAt,
      awardedPoints: awardedPoints ?? this.awardedPoints,
      synchronized: synchronized ?? this.synchronized,
      uploadState: uploadState ?? this.uploadState,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (destinationId.present) {
      map['destination_id'] = Variable<String>(destinationId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<String>(loggedAt.value);
    }
    if (awardedPoints.present) {
      map['awarded_points'] = Variable<int>(awardedPoints.value);
    }
    if (synchronized.present) {
      map['synchronized'] = Variable<int>(synchronized.value);
    }
    if (uploadState.present) {
      map['upload_state'] = Variable<String>(uploadState.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedCheckinsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('destinationId: $destinationId, ')
          ..write('method: $method, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('awardedPoints: $awardedPoints, ')
          ..write('synchronized: $synchronized, ')
          ..write('uploadState: $uploadState, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedSavedDestinationsTable extends CachedSavedDestinations
    with TableInfo<$CachedSavedDestinationsTable, CachedSavedDestination> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedSavedDestinationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _destinationIdMeta = const VerificationMeta(
    'destinationId',
  );
  @override
  late final GeneratedColumn<String> destinationId = GeneratedColumn<String>(
    'destination_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<String> savedAt = GeneratedColumn<String>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _synchronizedMeta = const VerificationMeta(
    'synchronized',
  );
  @override
  late final GeneratedColumn<int> synchronized = GeneratedColumn<int>(
    'synchronized',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [destinationId, savedAt, synchronized];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_saved_destinations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedSavedDestination> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('destination_id')) {
      context.handle(
        _destinationIdMeta,
        destinationId.isAcceptableOrUnknown(
          data['destination_id']!,
          _destinationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationIdMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    if (data.containsKey('synchronized')) {
      context.handle(
        _synchronizedMeta,
        synchronized.isAcceptableOrUnknown(
          data['synchronized']!,
          _synchronizedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {destinationId};
  @override
  CachedSavedDestination map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedSavedDestination(
      destinationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_id'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_at'],
      )!,
      synchronized: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synchronized'],
      )!,
    );
  }

  @override
  $CachedSavedDestinationsTable createAlias(String alias) {
    return $CachedSavedDestinationsTable(attachedDatabase, alias);
  }
}

class CachedSavedDestination extends DataClass
    implements Insertable<CachedSavedDestination> {
  final String destinationId;
  final String savedAt;
  final int synchronized;
  const CachedSavedDestination({
    required this.destinationId,
    required this.savedAt,
    required this.synchronized,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['destination_id'] = Variable<String>(destinationId);
    map['saved_at'] = Variable<String>(savedAt);
    map['synchronized'] = Variable<int>(synchronized);
    return map;
  }

  CachedSavedDestinationsCompanion toCompanion(bool nullToAbsent) {
    return CachedSavedDestinationsCompanion(
      destinationId: Value(destinationId),
      savedAt: Value(savedAt),
      synchronized: Value(synchronized),
    );
  }

  factory CachedSavedDestination.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedSavedDestination(
      destinationId: serializer.fromJson<String>(json['destinationId']),
      savedAt: serializer.fromJson<String>(json['savedAt']),
      synchronized: serializer.fromJson<int>(json['synchronized']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'destinationId': serializer.toJson<String>(destinationId),
      'savedAt': serializer.toJson<String>(savedAt),
      'synchronized': serializer.toJson<int>(synchronized),
    };
  }

  CachedSavedDestination copyWith({
    String? destinationId,
    String? savedAt,
    int? synchronized,
  }) => CachedSavedDestination(
    destinationId: destinationId ?? this.destinationId,
    savedAt: savedAt ?? this.savedAt,
    synchronized: synchronized ?? this.synchronized,
  );
  CachedSavedDestination copyWithCompanion(
    CachedSavedDestinationsCompanion data,
  ) {
    return CachedSavedDestination(
      destinationId: data.destinationId.present
          ? data.destinationId.value
          : this.destinationId,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      synchronized: data.synchronized.present
          ? data.synchronized.value
          : this.synchronized,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedSavedDestination(')
          ..write('destinationId: $destinationId, ')
          ..write('savedAt: $savedAt, ')
          ..write('synchronized: $synchronized')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(destinationId, savedAt, synchronized);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedSavedDestination &&
          other.destinationId == this.destinationId &&
          other.savedAt == this.savedAt &&
          other.synchronized == this.synchronized);
}

class CachedSavedDestinationsCompanion
    extends UpdateCompanion<CachedSavedDestination> {
  final Value<String> destinationId;
  final Value<String> savedAt;
  final Value<int> synchronized;
  final Value<int> rowid;
  const CachedSavedDestinationsCompanion({
    this.destinationId = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.synchronized = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedSavedDestinationsCompanion.insert({
    required String destinationId,
    required String savedAt,
    this.synchronized = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : destinationId = Value(destinationId),
       savedAt = Value(savedAt);
  static Insertable<CachedSavedDestination> custom({
    Expression<String>? destinationId,
    Expression<String>? savedAt,
    Expression<int>? synchronized,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (destinationId != null) 'destination_id': destinationId,
      if (savedAt != null) 'saved_at': savedAt,
      if (synchronized != null) 'synchronized': synchronized,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedSavedDestinationsCompanion copyWith({
    Value<String>? destinationId,
    Value<String>? savedAt,
    Value<int>? synchronized,
    Value<int>? rowid,
  }) {
    return CachedSavedDestinationsCompanion(
      destinationId: destinationId ?? this.destinationId,
      savedAt: savedAt ?? this.savedAt,
      synchronized: synchronized ?? this.synchronized,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (destinationId.present) {
      map['destination_id'] = Variable<String>(destinationId.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<String>(savedAt.value);
    }
    if (synchronized.present) {
      map['synchronized'] = Variable<int>(synchronized.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedSavedDestinationsCompanion(')
          ..write('destinationId: $destinationId, ')
          ..write('savedAt: $savedAt, ')
          ..write('synchronized: $synchronized, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxMutationsTable extends OutboxMutations
    with TableInfo<$OutboxMutationsTable, OutboxMutation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxMutationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _featureMeta = const VerificationMeta(
    'feature',
  );
  @override
  late final GeneratedColumn<String> feature = GeneratedColumn<String>(
    'feature',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _synchronizedMeta = const VerificationMeta(
    'synchronized',
  );
  @override
  late final GeneratedColumn<int> synchronized = GeneratedColumn<int>(
    'synchronized',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<String> expiresAt = GeneratedColumn<String>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    feature,
    operation,
    idempotencyKey,
    payload,
    synchronized,
    lastError,
    createdAt,
    updatedAt,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_mutations';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxMutation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('feature')) {
      context.handle(
        _featureMeta,
        feature.isAcceptableOrUnknown(data['feature']!, _featureMeta),
      );
    } else if (isInserting) {
      context.missing(_featureMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('synchronized')) {
      context.handle(
        _synchronizedMeta,
        synchronized.isAcceptableOrUnknown(
          data['synchronized']!,
          _synchronizedMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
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
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxMutation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxMutation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      feature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feature'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      synchronized: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synchronized'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expires_at'],
      ),
    );
  }

  @override
  $OutboxMutationsTable createAlias(String alias) {
    return $OutboxMutationsTable(attachedDatabase, alias);
  }
}

class OutboxMutation extends DataClass implements Insertable<OutboxMutation> {
  final String id;
  final String? userId;
  final String feature;
  final String operation;
  final String idempotencyKey;
  final String payload;
  final int synchronized;
  final String? lastError;
  final String createdAt;
  final String updatedAt;
  final String? expiresAt;
  const OutboxMutation({
    required this.id,
    this.userId,
    required this.feature,
    required this.operation,
    required this.idempotencyKey,
    required this.payload,
    required this.synchronized,
    this.lastError,
    required this.createdAt,
    required this.updatedAt,
    this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['feature'] = Variable<String>(feature);
    map['operation'] = Variable<String>(operation);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['payload'] = Variable<String>(payload);
    map['synchronized'] = Variable<int>(synchronized);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<String>(expiresAt);
    }
    return map;
  }

  OutboxMutationsCompanion toCompanion(bool nullToAbsent) {
    return OutboxMutationsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      feature: Value(feature),
      operation: Value(operation),
      idempotencyKey: Value(idempotencyKey),
      payload: Value(payload),
      synchronized: Value(synchronized),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
    );
  }

  factory OutboxMutation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxMutation(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      feature: serializer.fromJson<String>(json['feature']),
      operation: serializer.fromJson<String>(json['operation']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      payload: serializer.fromJson<String>(json['payload']),
      synchronized: serializer.fromJson<int>(json['synchronized']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
      expiresAt: serializer.fromJson<String?>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'feature': serializer.toJson<String>(feature),
      'operation': serializer.toJson<String>(operation),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'payload': serializer.toJson<String>(payload),
      'synchronized': serializer.toJson<int>(synchronized),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
      'expiresAt': serializer.toJson<String?>(expiresAt),
    };
  }

  OutboxMutation copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? feature,
    String? operation,
    String? idempotencyKey,
    String? payload,
    int? synchronized,
    Value<String?> lastError = const Value.absent(),
    String? createdAt,
    String? updatedAt,
    Value<String?> expiresAt = const Value.absent(),
  }) => OutboxMutation(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    feature: feature ?? this.feature,
    operation: operation ?? this.operation,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    payload: payload ?? this.payload,
    synchronized: synchronized ?? this.synchronized,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
  );
  OutboxMutation copyWithCompanion(OutboxMutationsCompanion data) {
    return OutboxMutation(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      feature: data.feature.present ? data.feature.value : this.feature,
      operation: data.operation.present ? data.operation.value : this.operation,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      payload: data.payload.present ? data.payload.value : this.payload,
      synchronized: data.synchronized.present
          ? data.synchronized.value
          : this.synchronized,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxMutation(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('feature: $feature, ')
          ..write('operation: $operation, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('payload: $payload, ')
          ..write('synchronized: $synchronized, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    feature,
    operation,
    idempotencyKey,
    payload,
    synchronized,
    lastError,
    createdAt,
    updatedAt,
    expiresAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxMutation &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.feature == this.feature &&
          other.operation == this.operation &&
          other.idempotencyKey == this.idempotencyKey &&
          other.payload == this.payload &&
          other.synchronized == this.synchronized &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.expiresAt == this.expiresAt);
}

class OutboxMutationsCompanion extends UpdateCompanion<OutboxMutation> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> feature;
  final Value<String> operation;
  final Value<String> idempotencyKey;
  final Value<String> payload;
  final Value<int> synchronized;
  final Value<String?> lastError;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<String?> expiresAt;
  final Value<int> rowid;
  const OutboxMutationsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.feature = const Value.absent(),
    this.operation = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.payload = const Value.absent(),
    this.synchronized = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutboxMutationsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String feature,
    required String operation,
    required String idempotencyKey,
    required String payload,
    this.synchronized = const Value.absent(),
    this.lastError = const Value.absent(),
    required String createdAt,
    required String updatedAt,
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       feature = Value(feature),
       operation = Value(operation),
       idempotencyKey = Value(idempotencyKey),
       payload = Value(payload),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<OutboxMutation> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? feature,
    Expression<String>? operation,
    Expression<String>? idempotencyKey,
    Expression<String>? payload,
    Expression<int>? synchronized,
    Expression<String>? lastError,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<String>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (feature != null) 'feature': feature,
      if (operation != null) 'operation': operation,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (payload != null) 'payload': payload,
      if (synchronized != null) 'synchronized': synchronized,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutboxMutationsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? feature,
    Value<String>? operation,
    Value<String>? idempotencyKey,
    Value<String>? payload,
    Value<int>? synchronized,
    Value<String?>? lastError,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<String?>? expiresAt,
    Value<int>? rowid,
  }) {
    return OutboxMutationsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      feature: feature ?? this.feature,
      operation: operation ?? this.operation,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      payload: payload ?? this.payload,
      synchronized: synchronized ?? this.synchronized,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (feature.present) {
      map['feature'] = Variable<String>(feature.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (synchronized.present) {
      map['synchronized'] = Variable<int>(synchronized.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<String>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxMutationsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('feature: $feature, ')
          ..write('operation: $operation, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('payload: $payload, ')
          ..write('synchronized: $synchronized, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QueuedGpsEvidenceTable extends QueuedGpsEvidence
    with TableInfo<$QueuedGpsEvidenceTable, QueuedGpsEvidenceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QueuedGpsEvidenceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _destinationIdMeta = const VerificationMeta(
    'destinationId',
  );
  @override
  late final GeneratedColumn<String> destinationId = GeneratedColumn<String>(
    'destination_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMMeta = const VerificationMeta(
    'accuracyM',
  );
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
    'accuracy_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gpsFixAtMeta = const VerificationMeta(
    'gpsFixAt',
  );
  @override
  late final GeneratedColumn<String> gpsFixAt = GeneratedColumn<String>(
    'gps_fix_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceAtMeta = const VerificationMeta(
    'deviceAt',
  );
  @override
  late final GeneratedColumn<String> deviceAt = GeneratedColumn<String>(
    'device_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isMockMeta = const VerificationMeta('isMock');
  @override
  late final GeneratedColumn<int> isMock = GeneratedColumn<int>(
    'is_mock',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deviceCompromisedMeta = const VerificationMeta(
    'deviceCompromised',
  );
  @override
  late final GeneratedColumn<int> deviceCompromised = GeneratedColumn<int>(
    'device_compromised',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fixCountMeta = const VerificationMeta(
    'fixCount',
  );
  @override
  late final GeneratedColumn<int> fixCount = GeneratedColumn<int>(
    'fix_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _dwellSecondsMeta = const VerificationMeta(
    'dwellSeconds',
  );
  @override
  late final GeneratedColumn<int> dwellSeconds = GeneratedColumn<int>(
    'dwell_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _uploadStateMeta = const VerificationMeta(
    'uploadState',
  );
  @override
  late final GeneratedColumn<String> uploadState = GeneratedColumn<String>(
    'upload_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending_upload'),
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<String> expiresAt = GeneratedColumn<String>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idempotencyKey,
    userId,
    destinationId,
    latitude,
    longitude,
    accuracyM,
    gpsFixAt,
    deviceAt,
    isMock,
    deviceCompromised,
    fixCount,
    dwellSeconds,
    uploadState,
    expiresAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queued_gps_evidence';
  @override
  VerificationContext validateIntegrity(
    Insertable<QueuedGpsEvidenceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('destination_id')) {
      context.handle(
        _destinationIdMeta,
        destinationId.isAcceptableOrUnknown(
          data['destination_id']!,
          _destinationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationIdMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(
        _accuracyMMeta,
        accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta),
      );
    } else if (isInserting) {
      context.missing(_accuracyMMeta);
    }
    if (data.containsKey('gps_fix_at')) {
      context.handle(
        _gpsFixAtMeta,
        gpsFixAt.isAcceptableOrUnknown(data['gps_fix_at']!, _gpsFixAtMeta),
      );
    } else if (isInserting) {
      context.missing(_gpsFixAtMeta);
    }
    if (data.containsKey('device_at')) {
      context.handle(
        _deviceAtMeta,
        deviceAt.isAcceptableOrUnknown(data['device_at']!, _deviceAtMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceAtMeta);
    }
    if (data.containsKey('is_mock')) {
      context.handle(
        _isMockMeta,
        isMock.isAcceptableOrUnknown(data['is_mock']!, _isMockMeta),
      );
    }
    if (data.containsKey('device_compromised')) {
      context.handle(
        _deviceCompromisedMeta,
        deviceCompromised.isAcceptableOrUnknown(
          data['device_compromised']!,
          _deviceCompromisedMeta,
        ),
      );
    }
    if (data.containsKey('fix_count')) {
      context.handle(
        _fixCountMeta,
        fixCount.isAcceptableOrUnknown(data['fix_count']!, _fixCountMeta),
      );
    }
    if (data.containsKey('dwell_seconds')) {
      context.handle(
        _dwellSecondsMeta,
        dwellSeconds.isAcceptableOrUnknown(
          data['dwell_seconds']!,
          _dwellSecondsMeta,
        ),
      );
    }
    if (data.containsKey('upload_state')) {
      context.handle(
        _uploadStateMeta,
        uploadState.isAcceptableOrUnknown(
          data['upload_state']!,
          _uploadStateMeta,
        ),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {idempotencyKey};
  @override
  QueuedGpsEvidenceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueuedGpsEvidenceData(
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      destinationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_id'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      accuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_m'],
      )!,
      gpsFixAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gps_fix_at'],
      )!,
      deviceAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_at'],
      )!,
      isMock: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_mock'],
      )!,
      deviceCompromised: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}device_compromised'],
      )!,
      fixCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fix_count'],
      )!,
      dwellSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dwell_seconds'],
      )!,
      uploadState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upload_state'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expires_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $QueuedGpsEvidenceTable createAlias(String alias) {
    return $QueuedGpsEvidenceTable(attachedDatabase, alias);
  }
}

class QueuedGpsEvidenceData extends DataClass
    implements Insertable<QueuedGpsEvidenceData> {
  final String idempotencyKey;
  final String? userId;
  final String destinationId;
  final double latitude;
  final double longitude;
  final double accuracyM;
  final String gpsFixAt;
  final String deviceAt;
  final int isMock;
  final int deviceCompromised;
  final int fixCount;
  final int dwellSeconds;
  final String uploadState;
  final String expiresAt;
  final String createdAt;
  const QueuedGpsEvidenceData({
    required this.idempotencyKey,
    this.userId,
    required this.destinationId,
    required this.latitude,
    required this.longitude,
    required this.accuracyM,
    required this.gpsFixAt,
    required this.deviceAt,
    required this.isMock,
    required this.deviceCompromised,
    required this.fixCount,
    required this.dwellSeconds,
    required this.uploadState,
    required this.expiresAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['destination_id'] = Variable<String>(destinationId);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['accuracy_m'] = Variable<double>(accuracyM);
    map['gps_fix_at'] = Variable<String>(gpsFixAt);
    map['device_at'] = Variable<String>(deviceAt);
    map['is_mock'] = Variable<int>(isMock);
    map['device_compromised'] = Variable<int>(deviceCompromised);
    map['fix_count'] = Variable<int>(fixCount);
    map['dwell_seconds'] = Variable<int>(dwellSeconds);
    map['upload_state'] = Variable<String>(uploadState);
    map['expires_at'] = Variable<String>(expiresAt);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  QueuedGpsEvidenceCompanion toCompanion(bool nullToAbsent) {
    return QueuedGpsEvidenceCompanion(
      idempotencyKey: Value(idempotencyKey),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      destinationId: Value(destinationId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      accuracyM: Value(accuracyM),
      gpsFixAt: Value(gpsFixAt),
      deviceAt: Value(deviceAt),
      isMock: Value(isMock),
      deviceCompromised: Value(deviceCompromised),
      fixCount: Value(fixCount),
      dwellSeconds: Value(dwellSeconds),
      uploadState: Value(uploadState),
      expiresAt: Value(expiresAt),
      createdAt: Value(createdAt),
    );
  }

  factory QueuedGpsEvidenceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueuedGpsEvidenceData(
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      userId: serializer.fromJson<String?>(json['userId']),
      destinationId: serializer.fromJson<String>(json['destinationId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      accuracyM: serializer.fromJson<double>(json['accuracyM']),
      gpsFixAt: serializer.fromJson<String>(json['gpsFixAt']),
      deviceAt: serializer.fromJson<String>(json['deviceAt']),
      isMock: serializer.fromJson<int>(json['isMock']),
      deviceCompromised: serializer.fromJson<int>(json['deviceCompromised']),
      fixCount: serializer.fromJson<int>(json['fixCount']),
      dwellSeconds: serializer.fromJson<int>(json['dwellSeconds']),
      uploadState: serializer.fromJson<String>(json['uploadState']),
      expiresAt: serializer.fromJson<String>(json['expiresAt']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'userId': serializer.toJson<String?>(userId),
      'destinationId': serializer.toJson<String>(destinationId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'accuracyM': serializer.toJson<double>(accuracyM),
      'gpsFixAt': serializer.toJson<String>(gpsFixAt),
      'deviceAt': serializer.toJson<String>(deviceAt),
      'isMock': serializer.toJson<int>(isMock),
      'deviceCompromised': serializer.toJson<int>(deviceCompromised),
      'fixCount': serializer.toJson<int>(fixCount),
      'dwellSeconds': serializer.toJson<int>(dwellSeconds),
      'uploadState': serializer.toJson<String>(uploadState),
      'expiresAt': serializer.toJson<String>(expiresAt),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  QueuedGpsEvidenceData copyWith({
    String? idempotencyKey,
    Value<String?> userId = const Value.absent(),
    String? destinationId,
    double? latitude,
    double? longitude,
    double? accuracyM,
    String? gpsFixAt,
    String? deviceAt,
    int? isMock,
    int? deviceCompromised,
    int? fixCount,
    int? dwellSeconds,
    String? uploadState,
    String? expiresAt,
    String? createdAt,
  }) => QueuedGpsEvidenceData(
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    userId: userId.present ? userId.value : this.userId,
    destinationId: destinationId ?? this.destinationId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    accuracyM: accuracyM ?? this.accuracyM,
    gpsFixAt: gpsFixAt ?? this.gpsFixAt,
    deviceAt: deviceAt ?? this.deviceAt,
    isMock: isMock ?? this.isMock,
    deviceCompromised: deviceCompromised ?? this.deviceCompromised,
    fixCount: fixCount ?? this.fixCount,
    dwellSeconds: dwellSeconds ?? this.dwellSeconds,
    uploadState: uploadState ?? this.uploadState,
    expiresAt: expiresAt ?? this.expiresAt,
    createdAt: createdAt ?? this.createdAt,
  );
  QueuedGpsEvidenceData copyWithCompanion(QueuedGpsEvidenceCompanion data) {
    return QueuedGpsEvidenceData(
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      userId: data.userId.present ? data.userId.value : this.userId,
      destinationId: data.destinationId.present
          ? data.destinationId.value
          : this.destinationId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      gpsFixAt: data.gpsFixAt.present ? data.gpsFixAt.value : this.gpsFixAt,
      deviceAt: data.deviceAt.present ? data.deviceAt.value : this.deviceAt,
      isMock: data.isMock.present ? data.isMock.value : this.isMock,
      deviceCompromised: data.deviceCompromised.present
          ? data.deviceCompromised.value
          : this.deviceCompromised,
      fixCount: data.fixCount.present ? data.fixCount.value : this.fixCount,
      dwellSeconds: data.dwellSeconds.present
          ? data.dwellSeconds.value
          : this.dwellSeconds,
      uploadState: data.uploadState.present
          ? data.uploadState.value
          : this.uploadState,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueuedGpsEvidenceData(')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('userId: $userId, ')
          ..write('destinationId: $destinationId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('gpsFixAt: $gpsFixAt, ')
          ..write('deviceAt: $deviceAt, ')
          ..write('isMock: $isMock, ')
          ..write('deviceCompromised: $deviceCompromised, ')
          ..write('fixCount: $fixCount, ')
          ..write('dwellSeconds: $dwellSeconds, ')
          ..write('uploadState: $uploadState, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idempotencyKey,
    userId,
    destinationId,
    latitude,
    longitude,
    accuracyM,
    gpsFixAt,
    deviceAt,
    isMock,
    deviceCompromised,
    fixCount,
    dwellSeconds,
    uploadState,
    expiresAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueuedGpsEvidenceData &&
          other.idempotencyKey == this.idempotencyKey &&
          other.userId == this.userId &&
          other.destinationId == this.destinationId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyM == this.accuracyM &&
          other.gpsFixAt == this.gpsFixAt &&
          other.deviceAt == this.deviceAt &&
          other.isMock == this.isMock &&
          other.deviceCompromised == this.deviceCompromised &&
          other.fixCount == this.fixCount &&
          other.dwellSeconds == this.dwellSeconds &&
          other.uploadState == this.uploadState &&
          other.expiresAt == this.expiresAt &&
          other.createdAt == this.createdAt);
}

class QueuedGpsEvidenceCompanion
    extends UpdateCompanion<QueuedGpsEvidenceData> {
  final Value<String> idempotencyKey;
  final Value<String?> userId;
  final Value<String> destinationId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> accuracyM;
  final Value<String> gpsFixAt;
  final Value<String> deviceAt;
  final Value<int> isMock;
  final Value<int> deviceCompromised;
  final Value<int> fixCount;
  final Value<int> dwellSeconds;
  final Value<String> uploadState;
  final Value<String> expiresAt;
  final Value<String> createdAt;
  final Value<int> rowid;
  const QueuedGpsEvidenceCompanion({
    this.idempotencyKey = const Value.absent(),
    this.userId = const Value.absent(),
    this.destinationId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.gpsFixAt = const Value.absent(),
    this.deviceAt = const Value.absent(),
    this.isMock = const Value.absent(),
    this.deviceCompromised = const Value.absent(),
    this.fixCount = const Value.absent(),
    this.dwellSeconds = const Value.absent(),
    this.uploadState = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QueuedGpsEvidenceCompanion.insert({
    required String idempotencyKey,
    this.userId = const Value.absent(),
    required String destinationId,
    required double latitude,
    required double longitude,
    required double accuracyM,
    required String gpsFixAt,
    required String deviceAt,
    this.isMock = const Value.absent(),
    this.deviceCompromised = const Value.absent(),
    this.fixCount = const Value.absent(),
    this.dwellSeconds = const Value.absent(),
    this.uploadState = const Value.absent(),
    required String expiresAt,
    required String createdAt,
    this.rowid = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       destinationId = Value(destinationId),
       latitude = Value(latitude),
       longitude = Value(longitude),
       accuracyM = Value(accuracyM),
       gpsFixAt = Value(gpsFixAt),
       deviceAt = Value(deviceAt),
       expiresAt = Value(expiresAt),
       createdAt = Value(createdAt);
  static Insertable<QueuedGpsEvidenceData> custom({
    Expression<String>? idempotencyKey,
    Expression<String>? userId,
    Expression<String>? destinationId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyM,
    Expression<String>? gpsFixAt,
    Expression<String>? deviceAt,
    Expression<int>? isMock,
    Expression<int>? deviceCompromised,
    Expression<int>? fixCount,
    Expression<int>? dwellSeconds,
    Expression<String>? uploadState,
    Expression<String>? expiresAt,
    Expression<String>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (userId != null) 'user_id': userId,
      if (destinationId != null) 'destination_id': destinationId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (gpsFixAt != null) 'gps_fix_at': gpsFixAt,
      if (deviceAt != null) 'device_at': deviceAt,
      if (isMock != null) 'is_mock': isMock,
      if (deviceCompromised != null) 'device_compromised': deviceCompromised,
      if (fixCount != null) 'fix_count': fixCount,
      if (dwellSeconds != null) 'dwell_seconds': dwellSeconds,
      if (uploadState != null) 'upload_state': uploadState,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QueuedGpsEvidenceCompanion copyWith({
    Value<String>? idempotencyKey,
    Value<String?>? userId,
    Value<String>? destinationId,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? accuracyM,
    Value<String>? gpsFixAt,
    Value<String>? deviceAt,
    Value<int>? isMock,
    Value<int>? deviceCompromised,
    Value<int>? fixCount,
    Value<int>? dwellSeconds,
    Value<String>? uploadState,
    Value<String>? expiresAt,
    Value<String>? createdAt,
    Value<int>? rowid,
  }) {
    return QueuedGpsEvidenceCompanion(
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      userId: userId ?? this.userId,
      destinationId: destinationId ?? this.destinationId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyM: accuracyM ?? this.accuracyM,
      gpsFixAt: gpsFixAt ?? this.gpsFixAt,
      deviceAt: deviceAt ?? this.deviceAt,
      isMock: isMock ?? this.isMock,
      deviceCompromised: deviceCompromised ?? this.deviceCompromised,
      fixCount: fixCount ?? this.fixCount,
      dwellSeconds: dwellSeconds ?? this.dwellSeconds,
      uploadState: uploadState ?? this.uploadState,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (destinationId.present) {
      map['destination_id'] = Variable<String>(destinationId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (gpsFixAt.present) {
      map['gps_fix_at'] = Variable<String>(gpsFixAt.value);
    }
    if (deviceAt.present) {
      map['device_at'] = Variable<String>(deviceAt.value);
    }
    if (isMock.present) {
      map['is_mock'] = Variable<int>(isMock.value);
    }
    if (deviceCompromised.present) {
      map['device_compromised'] = Variable<int>(deviceCompromised.value);
    }
    if (fixCount.present) {
      map['fix_count'] = Variable<int>(fixCount.value);
    }
    if (dwellSeconds.present) {
      map['dwell_seconds'] = Variable<int>(dwellSeconds.value);
    }
    if (uploadState.present) {
      map['upload_state'] = Variable<String>(uploadState.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<String>(expiresAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QueuedGpsEvidenceCompanion(')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('userId: $userId, ')
          ..write('destinationId: $destinationId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('gpsFixAt: $gpsFixAt, ')
          ..write('deviceAt: $deviceAt, ')
          ..write('isMock: $isMock, ')
          ..write('deviceCompromised: $deviceCompromised, ')
          ..write('fixCount: $fixCount, ')
          ..write('dwellSeconds: $dwellSeconds, ')
          ..write('uploadState: $uploadState, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OnboardingDraftsTable extends OnboardingDrafts
    with TableInfo<$OnboardingDraftsTable, OnboardingDraftData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OnboardingDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentStepMeta = const VerificationMeta(
    'currentStep',
  );
  @override
  late final GeneratedColumn<int> currentStep = GeneratedColumn<int>(
    'current_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriesMeta = const VerificationMeta(
    'categories',
  );
  @override
  late final GeneratedColumn<String> categories = GeneratedColumn<String>(
    'categories',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultiesMeta = const VerificationMeta(
    'difficulties',
  );
  @override
  late final GeneratedColumn<String> difficulties = GeneratedColumn<String>(
    'difficulties',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _homeRegionMeta = const VerificationMeta(
    'homeRegion',
  );
  @override
  late final GeneratedColumn<String> homeRegion = GeneratedColumn<String>(
    'home_region',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedLocallyMeta = const VerificationMeta(
    'completedLocally',
  );
  @override
  late final GeneratedColumn<int> completedLocally = GeneratedColumn<int>(
    'completed_locally',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    currentStep,
    categories,
    difficulties,
    homeRegion,
    completedLocally,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'onboarding_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<OnboardingDraftData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('current_step')) {
      context.handle(
        _currentStepMeta,
        currentStep.isAcceptableOrUnknown(
          data['current_step']!,
          _currentStepMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentStepMeta);
    }
    if (data.containsKey('categories')) {
      context.handle(
        _categoriesMeta,
        categories.isAcceptableOrUnknown(data['categories']!, _categoriesMeta),
      );
    } else if (isInserting) {
      context.missing(_categoriesMeta);
    }
    if (data.containsKey('difficulties')) {
      context.handle(
        _difficultiesMeta,
        difficulties.isAcceptableOrUnknown(
          data['difficulties']!,
          _difficultiesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_difficultiesMeta);
    }
    if (data.containsKey('home_region')) {
      context.handle(
        _homeRegionMeta,
        homeRegion.isAcceptableOrUnknown(data['home_region']!, _homeRegionMeta),
      );
    }
    if (data.containsKey('completed_locally')) {
      context.handle(
        _completedLocallyMeta,
        completedLocally.isAcceptableOrUnknown(
          data['completed_locally']!,
          _completedLocallyMeta,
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
  OnboardingDraftData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OnboardingDraftData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      currentStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_step'],
      )!,
      categories: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categories'],
      )!,
      difficulties: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulties'],
      )!,
      homeRegion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}home_region'],
      ),
      completedLocally: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_locally'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OnboardingDraftsTable createAlias(String alias) {
    return $OnboardingDraftsTable(attachedDatabase, alias);
  }
}

class OnboardingDraftData extends DataClass
    implements Insertable<OnboardingDraftData> {
  final String id;
  final int currentStep;
  final String categories;
  final String difficulties;
  final String? homeRegion;
  final int completedLocally;
  final String updatedAt;
  const OnboardingDraftData({
    required this.id,
    required this.currentStep,
    required this.categories,
    required this.difficulties,
    this.homeRegion,
    required this.completedLocally,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['current_step'] = Variable<int>(currentStep);
    map['categories'] = Variable<String>(categories);
    map['difficulties'] = Variable<String>(difficulties);
    if (!nullToAbsent || homeRegion != null) {
      map['home_region'] = Variable<String>(homeRegion);
    }
    map['completed_locally'] = Variable<int>(completedLocally);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  OnboardingDraftsCompanion toCompanion(bool nullToAbsent) {
    return OnboardingDraftsCompanion(
      id: Value(id),
      currentStep: Value(currentStep),
      categories: Value(categories),
      difficulties: Value(difficulties),
      homeRegion: homeRegion == null && nullToAbsent
          ? const Value.absent()
          : Value(homeRegion),
      completedLocally: Value(completedLocally),
      updatedAt: Value(updatedAt),
    );
  }

  factory OnboardingDraftData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OnboardingDraftData(
      id: serializer.fromJson<String>(json['id']),
      currentStep: serializer.fromJson<int>(json['currentStep']),
      categories: serializer.fromJson<String>(json['categories']),
      difficulties: serializer.fromJson<String>(json['difficulties']),
      homeRegion: serializer.fromJson<String?>(json['homeRegion']),
      completedLocally: serializer.fromJson<int>(json['completedLocally']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'currentStep': serializer.toJson<int>(currentStep),
      'categories': serializer.toJson<String>(categories),
      'difficulties': serializer.toJson<String>(difficulties),
      'homeRegion': serializer.toJson<String?>(homeRegion),
      'completedLocally': serializer.toJson<int>(completedLocally),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  OnboardingDraftData copyWith({
    String? id,
    int? currentStep,
    String? categories,
    String? difficulties,
    Value<String?> homeRegion = const Value.absent(),
    int? completedLocally,
    String? updatedAt,
  }) => OnboardingDraftData(
    id: id ?? this.id,
    currentStep: currentStep ?? this.currentStep,
    categories: categories ?? this.categories,
    difficulties: difficulties ?? this.difficulties,
    homeRegion: homeRegion.present ? homeRegion.value : this.homeRegion,
    completedLocally: completedLocally ?? this.completedLocally,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  OnboardingDraftData copyWithCompanion(OnboardingDraftsCompanion data) {
    return OnboardingDraftData(
      id: data.id.present ? data.id.value : this.id,
      currentStep: data.currentStep.present
          ? data.currentStep.value
          : this.currentStep,
      categories: data.categories.present
          ? data.categories.value
          : this.categories,
      difficulties: data.difficulties.present
          ? data.difficulties.value
          : this.difficulties,
      homeRegion: data.homeRegion.present
          ? data.homeRegion.value
          : this.homeRegion,
      completedLocally: data.completedLocally.present
          ? data.completedLocally.value
          : this.completedLocally,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OnboardingDraftData(')
          ..write('id: $id, ')
          ..write('currentStep: $currentStep, ')
          ..write('categories: $categories, ')
          ..write('difficulties: $difficulties, ')
          ..write('homeRegion: $homeRegion, ')
          ..write('completedLocally: $completedLocally, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    currentStep,
    categories,
    difficulties,
    homeRegion,
    completedLocally,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OnboardingDraftData &&
          other.id == this.id &&
          other.currentStep == this.currentStep &&
          other.categories == this.categories &&
          other.difficulties == this.difficulties &&
          other.homeRegion == this.homeRegion &&
          other.completedLocally == this.completedLocally &&
          other.updatedAt == this.updatedAt);
}

class OnboardingDraftsCompanion extends UpdateCompanion<OnboardingDraftData> {
  final Value<String> id;
  final Value<int> currentStep;
  final Value<String> categories;
  final Value<String> difficulties;
  final Value<String?> homeRegion;
  final Value<int> completedLocally;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const OnboardingDraftsCompanion({
    this.id = const Value.absent(),
    this.currentStep = const Value.absent(),
    this.categories = const Value.absent(),
    this.difficulties = const Value.absent(),
    this.homeRegion = const Value.absent(),
    this.completedLocally = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OnboardingDraftsCompanion.insert({
    required String id,
    required int currentStep,
    required String categories,
    required String difficulties,
    this.homeRegion = const Value.absent(),
    this.completedLocally = const Value.absent(),
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       currentStep = Value(currentStep),
       categories = Value(categories),
       difficulties = Value(difficulties),
       updatedAt = Value(updatedAt);
  static Insertable<OnboardingDraftData> custom({
    Expression<String>? id,
    Expression<int>? currentStep,
    Expression<String>? categories,
    Expression<String>? difficulties,
    Expression<String>? homeRegion,
    Expression<int>? completedLocally,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (currentStep != null) 'current_step': currentStep,
      if (categories != null) 'categories': categories,
      if (difficulties != null) 'difficulties': difficulties,
      if (homeRegion != null) 'home_region': homeRegion,
      if (completedLocally != null) 'completed_locally': completedLocally,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OnboardingDraftsCompanion copyWith({
    Value<String>? id,
    Value<int>? currentStep,
    Value<String>? categories,
    Value<String>? difficulties,
    Value<String?>? homeRegion,
    Value<int>? completedLocally,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return OnboardingDraftsCompanion(
      id: id ?? this.id,
      currentStep: currentStep ?? this.currentStep,
      categories: categories ?? this.categories,
      difficulties: difficulties ?? this.difficulties,
      homeRegion: homeRegion ?? this.homeRegion,
      completedLocally: completedLocally ?? this.completedLocally,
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
    if (currentStep.present) {
      map['current_step'] = Variable<int>(currentStep.value);
    }
    if (categories.present) {
      map['categories'] = Variable<String>(categories.value);
    }
    if (difficulties.present) {
      map['difficulties'] = Variable<String>(difficulties.value);
    }
    if (homeRegion.present) {
      map['home_region'] = Variable<String>(homeRegion.value);
    }
    if (completedLocally.present) {
      map['completed_locally'] = Variable<int>(completedLocally.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OnboardingDraftsCompanion(')
          ..write('id: $id, ')
          ..write('currentStep: $currentStep, ')
          ..write('categories: $categories, ')
          ..write('difficulties: $difficulties, ')
          ..write('homeRegion: $homeRegion, ')
          ..write('completedLocally: $completedLocally, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CacheEntriesTable cacheEntries = $CacheEntriesTable(this);
  late final $CachedDestinationsTable cachedDestinations =
      $CachedDestinationsTable(this);
  late final $CachedCheckinsTable cachedCheckins = $CachedCheckinsTable(this);
  late final $CachedSavedDestinationsTable cachedSavedDestinations =
      $CachedSavedDestinationsTable(this);
  late final $OutboxMutationsTable outboxMutations = $OutboxMutationsTable(
    this,
  );
  late final $QueuedGpsEvidenceTable queuedGpsEvidence =
      $QueuedGpsEvidenceTable(this);
  late final $OnboardingDraftsTable onboardingDrafts = $OnboardingDraftsTable(
    this,
  );
  late final Index outboxMutationsPending = Index(
    'outbox_mutations_pending',
    'CREATE INDEX outbox_mutations_pending ON outbox_mutations (synchronized, created_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cacheEntries,
    cachedDestinations,
    cachedCheckins,
    cachedSavedDestinations,
    outboxMutations,
    queuedGpsEvidence,
    onboardingDrafts,
    outboxMutationsPending,
  ];
}

typedef $$CacheEntriesTableCreateCompanionBuilder =
    CacheEntriesCompanion Function({
      required String cacheKey,
      required String payload,
      required String fetchedAt,
      Value<int> rowid,
    });
typedef $$CacheEntriesTableUpdateCompanionBuilder =
    CacheEntriesCompanion Function({
      Value<String> cacheKey,
      Value<String> payload,
      Value<String> fetchedAt,
      Value<int> rowid,
    });

class $$CacheEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CacheEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CacheEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CacheEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CacheEntriesTable,
          CacheEntry,
          $$CacheEntriesTableFilterComposer,
          $$CacheEntriesTableOrderingComposer,
          $$CacheEntriesTableAnnotationComposer,
          $$CacheEntriesTableCreateCompanionBuilder,
          $$CacheEntriesTableUpdateCompanionBuilder,
          (
            CacheEntry,
            BaseReferences<_$AppDatabase, $CacheEntriesTable, CacheEntry>,
          ),
          CacheEntry,
          PrefetchHooks Function()
        > {
  $$CacheEntriesTableTableManager(_$AppDatabase db, $CacheEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CacheEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CacheEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CacheEntriesCompanion(
                cacheKey: cacheKey,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String payload,
                required String fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CacheEntriesCompanion.insert(
                cacheKey: cacheKey,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CacheEntriesTable, CacheEntry>(table),
                  BaseReferences<_$AppDatabase, $CacheEntriesTable, CacheEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CacheEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CacheEntriesTable,
      CacheEntry,
      $$CacheEntriesTableFilterComposer,
      $$CacheEntriesTableOrderingComposer,
      $$CacheEntriesTableAnnotationComposer,
      $$CacheEntriesTableCreateCompanionBuilder,
      $$CacheEntriesTableUpdateCompanionBuilder,
      (
        CacheEntry,
        BaseReferences<_$AppDatabase, $CacheEntriesTable, CacheEntry>,
      ),
      CacheEntry,
      PrefetchHooks Function()
    >;
typedef $$CachedDestinationsTableCreateCompanionBuilder =
    CachedDestinationsCompanion Function({
      required String id,
      required String name,
      required String category,
      required String difficulty,
      required String region,
      required double latitude,
      required double longitude,
      Value<int?> elevationM,
      required int claimRadiusM,
      Value<String> accessStatus,
      Value<String?> accessStatusCheckedAt,
      required String payload,
      required String fetchedAt,
      Value<int> rowid,
    });
typedef $$CachedDestinationsTableUpdateCompanionBuilder =
    CachedDestinationsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> category,
      Value<String> difficulty,
      Value<String> region,
      Value<double> latitude,
      Value<double> longitude,
      Value<int?> elevationM,
      Value<int> claimRadiusM,
      Value<String> accessStatus,
      Value<String?> accessStatusCheckedAt,
      Value<String> payload,
      Value<String> fetchedAt,
      Value<int> rowid,
    });

class $$CachedDestinationsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedDestinationsTable> {
  $$CachedDestinationsTableFilterComposer({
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

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get claimRadiusM => $composableBuilder(
    column: $table.claimRadiusM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessStatusCheckedAt => $composableBuilder(
    column: $table.accessStatusCheckedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedDestinationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedDestinationsTable> {
  $$CachedDestinationsTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get claimRadiusM => $composableBuilder(
    column: $table.claimRadiusM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessStatusCheckedAt => $composableBuilder(
    column: $table.accessStatusCheckedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedDestinationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedDestinationsTable> {
  $$CachedDestinationsTableAnnotationComposer({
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

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<int> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => column,
  );

  GeneratedColumn<int> get claimRadiusM => $composableBuilder(
    column: $table.claimRadiusM,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessStatus => $composableBuilder(
    column: $table.accessStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accessStatusCheckedAt => $composableBuilder(
    column: $table.accessStatusCheckedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedDestinationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedDestinationsTable,
          CachedDestination,
          $$CachedDestinationsTableFilterComposer,
          $$CachedDestinationsTableOrderingComposer,
          $$CachedDestinationsTableAnnotationComposer,
          $$CachedDestinationsTableCreateCompanionBuilder,
          $$CachedDestinationsTableUpdateCompanionBuilder,
          (
            CachedDestination,
            BaseReferences<
              _$AppDatabase,
              $CachedDestinationsTable,
              CachedDestination
            >,
          ),
          CachedDestination,
          PrefetchHooks Function()
        > {
  $$CachedDestinationsTableTableManager(
    _$AppDatabase db,
    $CachedDestinationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedDestinationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedDestinationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedDestinationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> region = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<int?> elevationM = const Value.absent(),
                Value<int> claimRadiusM = const Value.absent(),
                Value<String> accessStatus = const Value.absent(),
                Value<String?> accessStatusCheckedAt = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedDestinationsCompanion(
                id: id,
                name: name,
                category: category,
                difficulty: difficulty,
                region: region,
                latitude: latitude,
                longitude: longitude,
                elevationM: elevationM,
                claimRadiusM: claimRadiusM,
                accessStatus: accessStatus,
                accessStatusCheckedAt: accessStatusCheckedAt,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String category,
                required String difficulty,
                required String region,
                required double latitude,
                required double longitude,
                Value<int?> elevationM = const Value.absent(),
                required int claimRadiusM,
                Value<String> accessStatus = const Value.absent(),
                Value<String?> accessStatusCheckedAt = const Value.absent(),
                required String payload,
                required String fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedDestinationsCompanion.insert(
                id: id,
                name: name,
                category: category,
                difficulty: difficulty,
                region: region,
                latitude: latitude,
                longitude: longitude,
                elevationM: elevationM,
                claimRadiusM: claimRadiusM,
                accessStatus: accessStatus,
                accessStatusCheckedAt: accessStatusCheckedAt,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedDestinationsTable, CachedDestination>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedDestinationsTable,
                    CachedDestination
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedDestinationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedDestinationsTable,
      CachedDestination,
      $$CachedDestinationsTableFilterComposer,
      $$CachedDestinationsTableOrderingComposer,
      $$CachedDestinationsTableAnnotationComposer,
      $$CachedDestinationsTableCreateCompanionBuilder,
      $$CachedDestinationsTableUpdateCompanionBuilder,
      (
        CachedDestination,
        BaseReferences<
          _$AppDatabase,
          $CachedDestinationsTable,
          CachedDestination
        >,
      ),
      CachedDestination,
      PrefetchHooks Function()
    >;
typedef $$CachedCheckinsTableCreateCompanionBuilder =
    CachedCheckinsCompanion Function({
      required String id,
      Value<String?> userId,
      required String destinationId,
      required String method,
      required String verificationStatus,
      required String loggedAt,
      Value<int> awardedPoints,
      Value<int> synchronized,
      Value<String> uploadState,
      required String payload,
      Value<int> rowid,
    });
typedef $$CachedCheckinsTableUpdateCompanionBuilder =
    CachedCheckinsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> destinationId,
      Value<String> method,
      Value<String> verificationStatus,
      Value<String> loggedAt,
      Value<int> awardedPoints,
      Value<int> synchronized,
      Value<String> uploadState,
      Value<String> payload,
      Value<int> rowid,
    });

class $$CachedCheckinsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedCheckinsTable> {
  $$CachedCheckinsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationId => $composableBuilder(
    column: $table.destinationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get awardedPoints => $composableBuilder(
    column: $table.awardedPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get synchronized => $composableBuilder(
    column: $table.synchronized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedCheckinsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedCheckinsTable> {
  $$CachedCheckinsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationId => $composableBuilder(
    column: $table.destinationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get awardedPoints => $composableBuilder(
    column: $table.awardedPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get synchronized => $composableBuilder(
    column: $table.synchronized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedCheckinsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedCheckinsTable> {
  $$CachedCheckinsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get destinationId => $composableBuilder(
    column: $table.destinationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<int> get awardedPoints => $composableBuilder(
    column: $table.awardedPoints,
    builder: (column) => column,
  );

  GeneratedColumn<int> get synchronized => $composableBuilder(
    column: $table.synchronized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$CachedCheckinsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedCheckinsTable,
          CachedCheckin,
          $$CachedCheckinsTableFilterComposer,
          $$CachedCheckinsTableOrderingComposer,
          $$CachedCheckinsTableAnnotationComposer,
          $$CachedCheckinsTableCreateCompanionBuilder,
          $$CachedCheckinsTableUpdateCompanionBuilder,
          (
            CachedCheckin,
            BaseReferences<_$AppDatabase, $CachedCheckinsTable, CachedCheckin>,
          ),
          CachedCheckin,
          PrefetchHooks Function()
        > {
  $$CachedCheckinsTableTableManager(
    _$AppDatabase db,
    $CachedCheckinsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCheckinsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedCheckinsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedCheckinsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> destinationId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> verificationStatus = const Value.absent(),
                Value<String> loggedAt = const Value.absent(),
                Value<int> awardedPoints = const Value.absent(),
                Value<int> synchronized = const Value.absent(),
                Value<String> uploadState = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedCheckinsCompanion(
                id: id,
                userId: userId,
                destinationId: destinationId,
                method: method,
                verificationStatus: verificationStatus,
                loggedAt: loggedAt,
                awardedPoints: awardedPoints,
                synchronized: synchronized,
                uploadState: uploadState,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String destinationId,
                required String method,
                required String verificationStatus,
                required String loggedAt,
                Value<int> awardedPoints = const Value.absent(),
                Value<int> synchronized = const Value.absent(),
                Value<String> uploadState = const Value.absent(),
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CachedCheckinsCompanion.insert(
                id: id,
                userId: userId,
                destinationId: destinationId,
                method: method,
                verificationStatus: verificationStatus,
                loggedAt: loggedAt,
                awardedPoints: awardedPoints,
                synchronized: synchronized,
                uploadState: uploadState,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedCheckinsTable, CachedCheckin>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedCheckinsTable,
                    CachedCheckin
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedCheckinsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedCheckinsTable,
      CachedCheckin,
      $$CachedCheckinsTableFilterComposer,
      $$CachedCheckinsTableOrderingComposer,
      $$CachedCheckinsTableAnnotationComposer,
      $$CachedCheckinsTableCreateCompanionBuilder,
      $$CachedCheckinsTableUpdateCompanionBuilder,
      (
        CachedCheckin,
        BaseReferences<_$AppDatabase, $CachedCheckinsTable, CachedCheckin>,
      ),
      CachedCheckin,
      PrefetchHooks Function()
    >;
typedef $$CachedSavedDestinationsTableCreateCompanionBuilder =
    CachedSavedDestinationsCompanion Function({
      required String destinationId,
      required String savedAt,
      Value<int> synchronized,
      Value<int> rowid,
    });
typedef $$CachedSavedDestinationsTableUpdateCompanionBuilder =
    CachedSavedDestinationsCompanion Function({
      Value<String> destinationId,
      Value<String> savedAt,
      Value<int> synchronized,
      Value<int> rowid,
    });

class $$CachedSavedDestinationsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedSavedDestinationsTable> {
  $$CachedSavedDestinationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get destinationId => $composableBuilder(
    column: $table.destinationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get synchronized => $composableBuilder(
    column: $table.synchronized,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedSavedDestinationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedSavedDestinationsTable> {
  $$CachedSavedDestinationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get destinationId => $composableBuilder(
    column: $table.destinationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get synchronized => $composableBuilder(
    column: $table.synchronized,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedSavedDestinationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedSavedDestinationsTable> {
  $$CachedSavedDestinationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get destinationId => $composableBuilder(
    column: $table.destinationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<int> get synchronized => $composableBuilder(
    column: $table.synchronized,
    builder: (column) => column,
  );
}

class $$CachedSavedDestinationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedSavedDestinationsTable,
          CachedSavedDestination,
          $$CachedSavedDestinationsTableFilterComposer,
          $$CachedSavedDestinationsTableOrderingComposer,
          $$CachedSavedDestinationsTableAnnotationComposer,
          $$CachedSavedDestinationsTableCreateCompanionBuilder,
          $$CachedSavedDestinationsTableUpdateCompanionBuilder,
          (
            CachedSavedDestination,
            BaseReferences<
              _$AppDatabase,
              $CachedSavedDestinationsTable,
              CachedSavedDestination
            >,
          ),
          CachedSavedDestination,
          PrefetchHooks Function()
        > {
  $$CachedSavedDestinationsTableTableManager(
    _$AppDatabase db,
    $CachedSavedDestinationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedSavedDestinationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedSavedDestinationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedSavedDestinationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> destinationId = const Value.absent(),
                Value<String> savedAt = const Value.absent(),
                Value<int> synchronized = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSavedDestinationsCompanion(
                destinationId: destinationId,
                savedAt: savedAt,
                synchronized: synchronized,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String destinationId,
                required String savedAt,
                Value<int> synchronized = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSavedDestinationsCompanion.insert(
                destinationId: destinationId,
                savedAt: savedAt,
                synchronized: synchronized,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CachedSavedDestinationsTable,
                    CachedSavedDestination
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedSavedDestinationsTable,
                    CachedSavedDestination
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedSavedDestinationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedSavedDestinationsTable,
      CachedSavedDestination,
      $$CachedSavedDestinationsTableFilterComposer,
      $$CachedSavedDestinationsTableOrderingComposer,
      $$CachedSavedDestinationsTableAnnotationComposer,
      $$CachedSavedDestinationsTableCreateCompanionBuilder,
      $$CachedSavedDestinationsTableUpdateCompanionBuilder,
      (
        CachedSavedDestination,
        BaseReferences<
          _$AppDatabase,
          $CachedSavedDestinationsTable,
          CachedSavedDestination
        >,
      ),
      CachedSavedDestination,
      PrefetchHooks Function()
    >;
typedef $$OutboxMutationsTableCreateCompanionBuilder =
    OutboxMutationsCompanion Function({
      required String id,
      Value<String?> userId,
      required String feature,
      required String operation,
      required String idempotencyKey,
      required String payload,
      Value<int> synchronized,
      Value<String?> lastError,
      required String createdAt,
      required String updatedAt,
      Value<String?> expiresAt,
      Value<int> rowid,
    });
typedef $$OutboxMutationsTableUpdateCompanionBuilder =
    OutboxMutationsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> feature,
      Value<String> operation,
      Value<String> idempotencyKey,
      Value<String> payload,
      Value<int> synchronized,
      Value<String?> lastError,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<String?> expiresAt,
      Value<int> rowid,
    });

class $$OutboxMutationsTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxMutationsTable> {
  $$OutboxMutationsTableFilterComposer({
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

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get synchronized => $composableBuilder(
    column: $table.synchronized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxMutationsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxMutationsTable> {
  $$OutboxMutationsTableOrderingComposer({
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

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get synchronized => $composableBuilder(
    column: $table.synchronized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxMutationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxMutationsTable> {
  $$OutboxMutationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get feature =>
      $composableBuilder(column: $table.feature, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get synchronized => $composableBuilder(
    column: $table.synchronized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$OutboxMutationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxMutationsTable,
          OutboxMutation,
          $$OutboxMutationsTableFilterComposer,
          $$OutboxMutationsTableOrderingComposer,
          $$OutboxMutationsTableAnnotationComposer,
          $$OutboxMutationsTableCreateCompanionBuilder,
          $$OutboxMutationsTableUpdateCompanionBuilder,
          (
            OutboxMutation,
            BaseReferences<
              _$AppDatabase,
              $OutboxMutationsTable,
              OutboxMutation
            >,
          ),
          OutboxMutation,
          PrefetchHooks Function()
        > {
  $$OutboxMutationsTableTableManager(
    _$AppDatabase db,
    $OutboxMutationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxMutationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxMutationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxMutationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> feature = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> synchronized = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<String?> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxMutationsCompanion(
                id: id,
                userId: userId,
                feature: feature,
                operation: operation,
                idempotencyKey: idempotencyKey,
                payload: payload,
                synchronized: synchronized,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String feature,
                required String operation,
                required String idempotencyKey,
                required String payload,
                Value<int> synchronized = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required String createdAt,
                required String updatedAt,
                Value<String?> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutboxMutationsCompanion.insert(
                id: id,
                userId: userId,
                feature: feature,
                operation: operation,
                idempotencyKey: idempotencyKey,
                payload: payload,
                synchronized: synchronized,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxMutationsTable, OutboxMutation>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OutboxMutationsTable,
                    OutboxMutation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxMutationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxMutationsTable,
      OutboxMutation,
      $$OutboxMutationsTableFilterComposer,
      $$OutboxMutationsTableOrderingComposer,
      $$OutboxMutationsTableAnnotationComposer,
      $$OutboxMutationsTableCreateCompanionBuilder,
      $$OutboxMutationsTableUpdateCompanionBuilder,
      (
        OutboxMutation,
        BaseReferences<_$AppDatabase, $OutboxMutationsTable, OutboxMutation>,
      ),
      OutboxMutation,
      PrefetchHooks Function()
    >;
typedef $$QueuedGpsEvidenceTableCreateCompanionBuilder =
    QueuedGpsEvidenceCompanion Function({
      required String idempotencyKey,
      Value<String?> userId,
      required String destinationId,
      required double latitude,
      required double longitude,
      required double accuracyM,
      required String gpsFixAt,
      required String deviceAt,
      Value<int> isMock,
      Value<int> deviceCompromised,
      Value<int> fixCount,
      Value<int> dwellSeconds,
      Value<String> uploadState,
      required String expiresAt,
      required String createdAt,
      Value<int> rowid,
    });
typedef $$QueuedGpsEvidenceTableUpdateCompanionBuilder =
    QueuedGpsEvidenceCompanion Function({
      Value<String> idempotencyKey,
      Value<String?> userId,
      Value<String> destinationId,
      Value<double> latitude,
      Value<double> longitude,
      Value<double> accuracyM,
      Value<String> gpsFixAt,
      Value<String> deviceAt,
      Value<int> isMock,
      Value<int> deviceCompromised,
      Value<int> fixCount,
      Value<int> dwellSeconds,
      Value<String> uploadState,
      Value<String> expiresAt,
      Value<String> createdAt,
      Value<int> rowid,
    });

class $$QueuedGpsEvidenceTableFilterComposer
    extends Composer<_$AppDatabase, $QueuedGpsEvidenceTable> {
  $$QueuedGpsEvidenceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destinationId => $composableBuilder(
    column: $table.destinationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gpsFixAt => $composableBuilder(
    column: $table.gpsFixAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceAt => $composableBuilder(
    column: $table.deviceAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isMock => $composableBuilder(
    column: $table.isMock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deviceCompromised => $composableBuilder(
    column: $table.deviceCompromised,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fixCount => $composableBuilder(
    column: $table.fixCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dwellSeconds => $composableBuilder(
    column: $table.dwellSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QueuedGpsEvidenceTableOrderingComposer
    extends Composer<_$AppDatabase, $QueuedGpsEvidenceTable> {
  $$QueuedGpsEvidenceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destinationId => $composableBuilder(
    column: $table.destinationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gpsFixAt => $composableBuilder(
    column: $table.gpsFixAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceAt => $composableBuilder(
    column: $table.deviceAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isMock => $composableBuilder(
    column: $table.isMock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deviceCompromised => $composableBuilder(
    column: $table.deviceCompromised,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixCount => $composableBuilder(
    column: $table.fixCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dwellSeconds => $composableBuilder(
    column: $table.dwellSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QueuedGpsEvidenceTableAnnotationComposer
    extends Composer<_$AppDatabase, $QueuedGpsEvidenceTable> {
  $$QueuedGpsEvidenceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get destinationId => $composableBuilder(
    column: $table.destinationId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<String> get gpsFixAt =>
      $composableBuilder(column: $table.gpsFixAt, builder: (column) => column);

  GeneratedColumn<String> get deviceAt =>
      $composableBuilder(column: $table.deviceAt, builder: (column) => column);

  GeneratedColumn<int> get isMock =>
      $composableBuilder(column: $table.isMock, builder: (column) => column);

  GeneratedColumn<int> get deviceCompromised => $composableBuilder(
    column: $table.deviceCompromised,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fixCount =>
      $composableBuilder(column: $table.fixCount, builder: (column) => column);

  GeneratedColumn<int> get dwellSeconds => $composableBuilder(
    column: $table.dwellSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uploadState => $composableBuilder(
    column: $table.uploadState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$QueuedGpsEvidenceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QueuedGpsEvidenceTable,
          QueuedGpsEvidenceData,
          $$QueuedGpsEvidenceTableFilterComposer,
          $$QueuedGpsEvidenceTableOrderingComposer,
          $$QueuedGpsEvidenceTableAnnotationComposer,
          $$QueuedGpsEvidenceTableCreateCompanionBuilder,
          $$QueuedGpsEvidenceTableUpdateCompanionBuilder,
          (
            QueuedGpsEvidenceData,
            BaseReferences<
              _$AppDatabase,
              $QueuedGpsEvidenceTable,
              QueuedGpsEvidenceData
            >,
          ),
          QueuedGpsEvidenceData,
          PrefetchHooks Function()
        > {
  $$QueuedGpsEvidenceTableTableManager(
    _$AppDatabase db,
    $QueuedGpsEvidenceTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QueuedGpsEvidenceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QueuedGpsEvidenceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QueuedGpsEvidenceTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> idempotencyKey = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> destinationId = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> accuracyM = const Value.absent(),
                Value<String> gpsFixAt = const Value.absent(),
                Value<String> deviceAt = const Value.absent(),
                Value<int> isMock = const Value.absent(),
                Value<int> deviceCompromised = const Value.absent(),
                Value<int> fixCount = const Value.absent(),
                Value<int> dwellSeconds = const Value.absent(),
                Value<String> uploadState = const Value.absent(),
                Value<String> expiresAt = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QueuedGpsEvidenceCompanion(
                idempotencyKey: idempotencyKey,
                userId: userId,
                destinationId: destinationId,
                latitude: latitude,
                longitude: longitude,
                accuracyM: accuracyM,
                gpsFixAt: gpsFixAt,
                deviceAt: deviceAt,
                isMock: isMock,
                deviceCompromised: deviceCompromised,
                fixCount: fixCount,
                dwellSeconds: dwellSeconds,
                uploadState: uploadState,
                expiresAt: expiresAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idempotencyKey,
                Value<String?> userId = const Value.absent(),
                required String destinationId,
                required double latitude,
                required double longitude,
                required double accuracyM,
                required String gpsFixAt,
                required String deviceAt,
                Value<int> isMock = const Value.absent(),
                Value<int> deviceCompromised = const Value.absent(),
                Value<int> fixCount = const Value.absent(),
                Value<int> dwellSeconds = const Value.absent(),
                Value<String> uploadState = const Value.absent(),
                required String expiresAt,
                required String createdAt,
                Value<int> rowid = const Value.absent(),
              }) => QueuedGpsEvidenceCompanion.insert(
                idempotencyKey: idempotencyKey,
                userId: userId,
                destinationId: destinationId,
                latitude: latitude,
                longitude: longitude,
                accuracyM: accuracyM,
                gpsFixAt: gpsFixAt,
                deviceAt: deviceAt,
                isMock: isMock,
                deviceCompromised: deviceCompromised,
                fixCount: fixCount,
                dwellSeconds: dwellSeconds,
                uploadState: uploadState,
                expiresAt: expiresAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QueuedGpsEvidenceTable, QueuedGpsEvidenceData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $QueuedGpsEvidenceTable,
                    QueuedGpsEvidenceData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QueuedGpsEvidenceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QueuedGpsEvidenceTable,
      QueuedGpsEvidenceData,
      $$QueuedGpsEvidenceTableFilterComposer,
      $$QueuedGpsEvidenceTableOrderingComposer,
      $$QueuedGpsEvidenceTableAnnotationComposer,
      $$QueuedGpsEvidenceTableCreateCompanionBuilder,
      $$QueuedGpsEvidenceTableUpdateCompanionBuilder,
      (
        QueuedGpsEvidenceData,
        BaseReferences<
          _$AppDatabase,
          $QueuedGpsEvidenceTable,
          QueuedGpsEvidenceData
        >,
      ),
      QueuedGpsEvidenceData,
      PrefetchHooks Function()
    >;
typedef $$OnboardingDraftsTableCreateCompanionBuilder =
    OnboardingDraftsCompanion Function({
      required String id,
      required int currentStep,
      required String categories,
      required String difficulties,
      Value<String?> homeRegion,
      Value<int> completedLocally,
      required String updatedAt,
      Value<int> rowid,
    });
typedef $$OnboardingDraftsTableUpdateCompanionBuilder =
    OnboardingDraftsCompanion Function({
      Value<String> id,
      Value<int> currentStep,
      Value<String> categories,
      Value<String> difficulties,
      Value<String?> homeRegion,
      Value<int> completedLocally,
      Value<String> updatedAt,
      Value<int> rowid,
    });

class $$OnboardingDraftsTableFilterComposer
    extends Composer<_$AppDatabase, $OnboardingDraftsTable> {
  $$OnboardingDraftsTableFilterComposer({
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

  ColumnFilters<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulties => $composableBuilder(
    column: $table.difficulties,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get homeRegion => $composableBuilder(
    column: $table.homeRegion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedLocally => $composableBuilder(
    column: $table.completedLocally,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OnboardingDraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $OnboardingDraftsTable> {
  $$OnboardingDraftsTableOrderingComposer({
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

  ColumnOrderings<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulties => $composableBuilder(
    column: $table.difficulties,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get homeRegion => $composableBuilder(
    column: $table.homeRegion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedLocally => $composableBuilder(
    column: $table.completedLocally,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OnboardingDraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OnboardingDraftsTable> {
  $$OnboardingDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categories => $composableBuilder(
    column: $table.categories,
    builder: (column) => column,
  );

  GeneratedColumn<String> get difficulties => $composableBuilder(
    column: $table.difficulties,
    builder: (column) => column,
  );

  GeneratedColumn<String> get homeRegion => $composableBuilder(
    column: $table.homeRegion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedLocally => $composableBuilder(
    column: $table.completedLocally,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OnboardingDraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OnboardingDraftsTable,
          OnboardingDraftData,
          $$OnboardingDraftsTableFilterComposer,
          $$OnboardingDraftsTableOrderingComposer,
          $$OnboardingDraftsTableAnnotationComposer,
          $$OnboardingDraftsTableCreateCompanionBuilder,
          $$OnboardingDraftsTableUpdateCompanionBuilder,
          (
            OnboardingDraftData,
            BaseReferences<
              _$AppDatabase,
              $OnboardingDraftsTable,
              OnboardingDraftData
            >,
          ),
          OnboardingDraftData,
          PrefetchHooks Function()
        > {
  $$OnboardingDraftsTableTableManager(
    _$AppDatabase db,
    $OnboardingDraftsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OnboardingDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OnboardingDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OnboardingDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> currentStep = const Value.absent(),
                Value<String> categories = const Value.absent(),
                Value<String> difficulties = const Value.absent(),
                Value<String?> homeRegion = const Value.absent(),
                Value<int> completedLocally = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OnboardingDraftsCompanion(
                id: id,
                currentStep: currentStep,
                categories: categories,
                difficulties: difficulties,
                homeRegion: homeRegion,
                completedLocally: completedLocally,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int currentStep,
                required String categories,
                required String difficulties,
                Value<String?> homeRegion = const Value.absent(),
                Value<int> completedLocally = const Value.absent(),
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OnboardingDraftsCompanion.insert(
                id: id,
                currentStep: currentStep,
                categories: categories,
                difficulties: difficulties,
                homeRegion: homeRegion,
                completedLocally: completedLocally,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OnboardingDraftsTable, OnboardingDraftData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $OnboardingDraftsTable,
                    OnboardingDraftData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OnboardingDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OnboardingDraftsTable,
      OnboardingDraftData,
      $$OnboardingDraftsTableFilterComposer,
      $$OnboardingDraftsTableOrderingComposer,
      $$OnboardingDraftsTableAnnotationComposer,
      $$OnboardingDraftsTableCreateCompanionBuilder,
      $$OnboardingDraftsTableUpdateCompanionBuilder,
      (
        OnboardingDraftData,
        BaseReferences<
          _$AppDatabase,
          $OnboardingDraftsTable,
          OnboardingDraftData
        >,
      ),
      OnboardingDraftData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CacheEntriesTableTableManager get cacheEntries =>
      $$CacheEntriesTableTableManager(_db, _db.cacheEntries);
  $$CachedDestinationsTableTableManager get cachedDestinations =>
      $$CachedDestinationsTableTableManager(_db, _db.cachedDestinations);
  $$CachedCheckinsTableTableManager get cachedCheckins =>
      $$CachedCheckinsTableTableManager(_db, _db.cachedCheckins);
  $$CachedSavedDestinationsTableTableManager get cachedSavedDestinations =>
      $$CachedSavedDestinationsTableTableManager(
        _db,
        _db.cachedSavedDestinations,
      );
  $$OutboxMutationsTableTableManager get outboxMutations =>
      $$OutboxMutationsTableTableManager(_db, _db.outboxMutations);
  $$QueuedGpsEvidenceTableTableManager get queuedGpsEvidence =>
      $$QueuedGpsEvidenceTableTableManager(_db, _db.queuedGpsEvidence);
  $$OnboardingDraftsTableTableManager get onboardingDrafts =>
      $$OnboardingDraftsTableTableManager(_db, _db.onboardingDrafts);
}
