// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'space_database.dart';

// ignore_for_file: type=lint
class $SpaceSettingsTable extends SpaceSettings
    with TableInfo<$SpaceSettingsTable, SpaceSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpaceSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'space_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpaceSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  SpaceSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpaceSetting(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SpaceSettingsTable createAlias(String alias) {
    return $SpaceSettingsTable(attachedDatabase, alias);
  }
}

class SpaceSetting extends DataClass implements Insertable<SpaceSetting> {
  final String name;
  final String value;
  const SpaceSetting({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SpaceSettingsCompanion toCompanion(bool nullToAbsent) {
    return SpaceSettingsCompanion(name: Value(name), value: Value(value));
  }

  factory SpaceSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpaceSetting(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  SpaceSetting copyWith({String? name, String? value}) =>
      SpaceSetting(name: name ?? this.name, value: value ?? this.value);
  SpaceSetting copyWithCompanion(SpaceSettingsCompanion data) {
    return SpaceSetting(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpaceSetting(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpaceSetting &&
          other.name == this.name &&
          other.value == this.value);
}

class SpaceSettingsCompanion extends UpdateCompanion<SpaceSetting> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SpaceSettingsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpaceSettingsCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<SpaceSetting> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpaceSettingsCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SpaceSettingsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpaceSettingsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecentSearchEntriesTable extends RecentSearchEntries
    with TableInfo<$RecentSearchEntriesTable, RecentSearchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecentSearchEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foldedMeta = const VerificationMeta('folded');
  @override
  late final GeneratedColumn<String> folded = GeneratedColumn<String>(
    'folded',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [position, searchText, folded];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recent_searches';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecentSearchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    } else if (isInserting) {
      context.missing(_searchTextMeta);
    }
    if (data.containsKey('folded')) {
      context.handle(
        _foldedMeta,
        folded.isAcceptableOrUnknown(data['folded']!, _foldedMeta),
      );
    } else if (isInserting) {
      context.missing(_foldedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {position};
  @override
  RecentSearchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecentSearchRow(
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
      folded: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folded'],
      )!,
    );
  }

  @override
  $RecentSearchEntriesTable createAlias(String alias) {
    return $RecentSearchEntriesTable(attachedDatabase, alias);
  }
}

class RecentSearchRow extends DataClass implements Insertable<RecentSearchRow> {
  final int position;
  final String searchText;

  /// Texte en minuscules : une seule entrée par recherche, à la casse près.
  final String folded;
  const RecentSearchRow({
    required this.position,
    required this.searchText,
    required this.folded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['position'] = Variable<int>(position);
    map['search_text'] = Variable<String>(searchText);
    map['folded'] = Variable<String>(folded);
    return map;
  }

  RecentSearchEntriesCompanion toCompanion(bool nullToAbsent) {
    return RecentSearchEntriesCompanion(
      position: Value(position),
      searchText: Value(searchText),
      folded: Value(folded),
    );
  }

  factory RecentSearchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecentSearchRow(
      position: serializer.fromJson<int>(json['position']),
      searchText: serializer.fromJson<String>(json['searchText']),
      folded: serializer.fromJson<String>(json['folded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'position': serializer.toJson<int>(position),
      'searchText': serializer.toJson<String>(searchText),
      'folded': serializer.toJson<String>(folded),
    };
  }

  RecentSearchRow copyWith({
    int? position,
    String? searchText,
    String? folded,
  }) => RecentSearchRow(
    position: position ?? this.position,
    searchText: searchText ?? this.searchText,
    folded: folded ?? this.folded,
  );
  RecentSearchRow copyWithCompanion(RecentSearchEntriesCompanion data) {
    return RecentSearchRow(
      position: data.position.present ? data.position.value : this.position,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
      folded: data.folded.present ? data.folded.value : this.folded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecentSearchRow(')
          ..write('position: $position, ')
          ..write('searchText: $searchText, ')
          ..write('folded: $folded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(position, searchText, folded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecentSearchRow &&
          other.position == this.position &&
          other.searchText == this.searchText &&
          other.folded == this.folded);
}

class RecentSearchEntriesCompanion extends UpdateCompanion<RecentSearchRow> {
  final Value<int> position;
  final Value<String> searchText;
  final Value<String> folded;
  const RecentSearchEntriesCompanion({
    this.position = const Value.absent(),
    this.searchText = const Value.absent(),
    this.folded = const Value.absent(),
  });
  RecentSearchEntriesCompanion.insert({
    this.position = const Value.absent(),
    required String searchText,
    required String folded,
  }) : searchText = Value(searchText),
       folded = Value(folded);
  static Insertable<RecentSearchRow> custom({
    Expression<int>? position,
    Expression<String>? searchText,
    Expression<String>? folded,
  }) {
    return RawValuesInsertable({
      if (position != null) 'position': position,
      if (searchText != null) 'search_text': searchText,
      if (folded != null) 'folded': folded,
    });
  }

  RecentSearchEntriesCompanion copyWith({
    Value<int>? position,
    Value<String>? searchText,
    Value<String>? folded,
  }) {
    return RecentSearchEntriesCompanion(
      position: position ?? this.position,
      searchText: searchText ?? this.searchText,
      folded: folded ?? this.folded,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (folded.present) {
      map['folded'] = Variable<String>(folded.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecentSearchEntriesCompanion(')
          ..write('position: $position, ')
          ..write('searchText: $searchText, ')
          ..write('folded: $folded')
          ..write(')'))
        .toString();
  }
}

class $KeptSearchResultEntriesTable extends KeptSearchResultEntries
    with TableInfo<$KeptSearchResultEntriesTable, KeptSearchResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeptSearchResultEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _foldedMeta = const VerificationMeta('folded');
  @override
  late final GeneratedColumn<String> folded = GeneratedColumn<String>(
    'folded',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filterMeta = const VerificationMeta('filter');
  @override
  late final GeneratedColumn<String> filter = GeneratedColumn<String>(
    'filter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keptAtMeta = const VerificationMeta('keptAt');
  @override
  late final GeneratedColumn<DateTime> keptAt = GeneratedColumn<DateTime>(
    'kept_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultsMeta = const VerificationMeta(
    'results',
  );
  @override
  late final GeneratedColumn<String> results = GeneratedColumn<String>(
    'results',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    folded,
    filter,
    languageCode,
    keptAt,
    results,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kept_search_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeptSearchResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('folded')) {
      context.handle(
        _foldedMeta,
        folded.isAcceptableOrUnknown(data['folded']!, _foldedMeta),
      );
    } else if (isInserting) {
      context.missing(_foldedMeta);
    }
    if (data.containsKey('filter')) {
      context.handle(
        _filterMeta,
        filter.isAcceptableOrUnknown(data['filter']!, _filterMeta),
      );
    } else if (isInserting) {
      context.missing(_filterMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('kept_at')) {
      context.handle(
        _keptAtMeta,
        keptAt.isAcceptableOrUnknown(data['kept_at']!, _keptAtMeta),
      );
    } else if (isInserting) {
      context.missing(_keptAtMeta);
    }
    if (data.containsKey('results')) {
      context.handle(
        _resultsMeta,
        results.isAcceptableOrUnknown(data['results']!, _resultsMeta),
      );
    } else if (isInserting) {
      context.missing(_resultsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {folded, filter, languageCode};
  @override
  KeptSearchResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeptSearchResultRow(
      folded: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folded'],
      )!,
      filter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filter'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      keptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}kept_at'],
      )!,
      results: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}results'],
      )!,
    );
  }

  @override
  $KeptSearchResultEntriesTable createAlias(String alias) {
    return $KeptSearchResultEntriesTable(attachedDatabase, alias);
  }
}

class KeptSearchResultRow extends DataClass
    implements Insertable<KeptSearchResultRow> {
  /// Texte recherché en minuscules.
  final String folded;
  final String filter;
  final String languageCode;
  final DateTime keptAt;

  /// Corps `SearchResults` du contrat, en JSON.
  final String results;
  const KeptSearchResultRow({
    required this.folded,
    required this.filter,
    required this.languageCode,
    required this.keptAt,
    required this.results,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['folded'] = Variable<String>(folded);
    map['filter'] = Variable<String>(filter);
    map['language_code'] = Variable<String>(languageCode);
    map['kept_at'] = Variable<DateTime>(keptAt);
    map['results'] = Variable<String>(results);
    return map;
  }

  KeptSearchResultEntriesCompanion toCompanion(bool nullToAbsent) {
    return KeptSearchResultEntriesCompanion(
      folded: Value(folded),
      filter: Value(filter),
      languageCode: Value(languageCode),
      keptAt: Value(keptAt),
      results: Value(results),
    );
  }

  factory KeptSearchResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeptSearchResultRow(
      folded: serializer.fromJson<String>(json['folded']),
      filter: serializer.fromJson<String>(json['filter']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      keptAt: serializer.fromJson<DateTime>(json['keptAt']),
      results: serializer.fromJson<String>(json['results']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'folded': serializer.toJson<String>(folded),
      'filter': serializer.toJson<String>(filter),
      'languageCode': serializer.toJson<String>(languageCode),
      'keptAt': serializer.toJson<DateTime>(keptAt),
      'results': serializer.toJson<String>(results),
    };
  }

  KeptSearchResultRow copyWith({
    String? folded,
    String? filter,
    String? languageCode,
    DateTime? keptAt,
    String? results,
  }) => KeptSearchResultRow(
    folded: folded ?? this.folded,
    filter: filter ?? this.filter,
    languageCode: languageCode ?? this.languageCode,
    keptAt: keptAt ?? this.keptAt,
    results: results ?? this.results,
  );
  KeptSearchResultRow copyWithCompanion(KeptSearchResultEntriesCompanion data) {
    return KeptSearchResultRow(
      folded: data.folded.present ? data.folded.value : this.folded,
      filter: data.filter.present ? data.filter.value : this.filter,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      keptAt: data.keptAt.present ? data.keptAt.value : this.keptAt,
      results: data.results.present ? data.results.value : this.results,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeptSearchResultRow(')
          ..write('folded: $folded, ')
          ..write('filter: $filter, ')
          ..write('languageCode: $languageCode, ')
          ..write('keptAt: $keptAt, ')
          ..write('results: $results')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(folded, filter, languageCode, keptAt, results);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeptSearchResultRow &&
          other.folded == this.folded &&
          other.filter == this.filter &&
          other.languageCode == this.languageCode &&
          other.keptAt == this.keptAt &&
          other.results == this.results);
}

class KeptSearchResultEntriesCompanion
    extends UpdateCompanion<KeptSearchResultRow> {
  final Value<String> folded;
  final Value<String> filter;
  final Value<String> languageCode;
  final Value<DateTime> keptAt;
  final Value<String> results;
  final Value<int> rowid;
  const KeptSearchResultEntriesCompanion({
    this.folded = const Value.absent(),
    this.filter = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.keptAt = const Value.absent(),
    this.results = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeptSearchResultEntriesCompanion.insert({
    required String folded,
    required String filter,
    required String languageCode,
    required DateTime keptAt,
    required String results,
    this.rowid = const Value.absent(),
  }) : folded = Value(folded),
       filter = Value(filter),
       languageCode = Value(languageCode),
       keptAt = Value(keptAt),
       results = Value(results);
  static Insertable<KeptSearchResultRow> custom({
    Expression<String>? folded,
    Expression<String>? filter,
    Expression<String>? languageCode,
    Expression<DateTime>? keptAt,
    Expression<String>? results,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (folded != null) 'folded': folded,
      if (filter != null) 'filter': filter,
      if (languageCode != null) 'language_code': languageCode,
      if (keptAt != null) 'kept_at': keptAt,
      if (results != null) 'results': results,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeptSearchResultEntriesCompanion copyWith({
    Value<String>? folded,
    Value<String>? filter,
    Value<String>? languageCode,
    Value<DateTime>? keptAt,
    Value<String>? results,
    Value<int>? rowid,
  }) {
    return KeptSearchResultEntriesCompanion(
      folded: folded ?? this.folded,
      filter: filter ?? this.filter,
      languageCode: languageCode ?? this.languageCode,
      keptAt: keptAt ?? this.keptAt,
      results: results ?? this.results,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (folded.present) {
      map['folded'] = Variable<String>(folded.value);
    }
    if (filter.present) {
      map['filter'] = Variable<String>(filter.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (keptAt.present) {
      map['kept_at'] = Variable<DateTime>(keptAt.value);
    }
    if (results.present) {
      map['results'] = Variable<String>(results.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeptSearchResultEntriesCompanion(')
          ..write('folded: $folded, ')
          ..write('filter: $filter, ')
          ..write('languageCode: $languageCode, ')
          ..write('keptAt: $keptAt, ')
          ..write('results: $results, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KeptCatalogPageEntriesTable extends KeptCatalogPageEntries
    with TableInfo<$KeptCatalogPageEntriesTable, KeptCatalogPageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeptCatalogPageEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageIdMeta = const VerificationMeta('pageId');
  @override
  late final GeneratedColumn<String> pageId = GeneratedColumn<String>(
    'page_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    pageId,
    languageCode,
    body,
    fetchedAt,
    openedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kept_catalog_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeptCatalogPageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('page_id')) {
      context.handle(
        _pageIdMeta,
        pageId.isAcceptableOrUnknown(data['page_id']!, _pageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pageIdMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_openedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, pageId, languageCode};
  @override
  KeptCatalogPageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeptCatalogPageRow(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      pageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page_id'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      )!,
    );
  }

  @override
  $KeptCatalogPageEntriesTable createAlias(String alias) {
    return $KeptCatalogPageEntriesTable(attachedDatabase, alias);
  }
}

class KeptCatalogPageRow extends DataClass
    implements Insertable<KeptCatalogPageRow> {
  /// `album`, `artist` ou `playlist`.
  final String kind;
  final String pageId;
  final String languageCode;

  /// Corps de la page, en JSON.
  final String body;
  final DateTime fetchedAt;
  final DateTime openedAt;
  const KeptCatalogPageRow({
    required this.kind,
    required this.pageId,
    required this.languageCode,
    required this.body,
    required this.fetchedAt,
    required this.openedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['page_id'] = Variable<String>(pageId);
    map['language_code'] = Variable<String>(languageCode);
    map['body'] = Variable<String>(body);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    map['opened_at'] = Variable<DateTime>(openedAt);
    return map;
  }

  KeptCatalogPageEntriesCompanion toCompanion(bool nullToAbsent) {
    return KeptCatalogPageEntriesCompanion(
      kind: Value(kind),
      pageId: Value(pageId),
      languageCode: Value(languageCode),
      body: Value(body),
      fetchedAt: Value(fetchedAt),
      openedAt: Value(openedAt),
    );
  }

  factory KeptCatalogPageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeptCatalogPageRow(
      kind: serializer.fromJson<String>(json['kind']),
      pageId: serializer.fromJson<String>(json['pageId']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      body: serializer.fromJson<String>(json['body']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
      openedAt: serializer.fromJson<DateTime>(json['openedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'pageId': serializer.toJson<String>(pageId),
      'languageCode': serializer.toJson<String>(languageCode),
      'body': serializer.toJson<String>(body),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
      'openedAt': serializer.toJson<DateTime>(openedAt),
    };
  }

  KeptCatalogPageRow copyWith({
    String? kind,
    String? pageId,
    String? languageCode,
    String? body,
    DateTime? fetchedAt,
    DateTime? openedAt,
  }) => KeptCatalogPageRow(
    kind: kind ?? this.kind,
    pageId: pageId ?? this.pageId,
    languageCode: languageCode ?? this.languageCode,
    body: body ?? this.body,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    openedAt: openedAt ?? this.openedAt,
  );
  KeptCatalogPageRow copyWithCompanion(KeptCatalogPageEntriesCompanion data) {
    return KeptCatalogPageRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      pageId: data.pageId.present ? data.pageId.value : this.pageId,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      body: data.body.present ? data.body.value : this.body,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeptCatalogPageRow(')
          ..write('kind: $kind, ')
          ..write('pageId: $pageId, ')
          ..write('languageCode: $languageCode, ')
          ..write('body: $body, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('openedAt: $openedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(kind, pageId, languageCode, body, fetchedAt, openedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeptCatalogPageRow &&
          other.kind == this.kind &&
          other.pageId == this.pageId &&
          other.languageCode == this.languageCode &&
          other.body == this.body &&
          other.fetchedAt == this.fetchedAt &&
          other.openedAt == this.openedAt);
}

class KeptCatalogPageEntriesCompanion
    extends UpdateCompanion<KeptCatalogPageRow> {
  final Value<String> kind;
  final Value<String> pageId;
  final Value<String> languageCode;
  final Value<String> body;
  final Value<DateTime> fetchedAt;
  final Value<DateTime> openedAt;
  final Value<int> rowid;
  const KeptCatalogPageEntriesCompanion({
    this.kind = const Value.absent(),
    this.pageId = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.body = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeptCatalogPageEntriesCompanion.insert({
    required String kind,
    required String pageId,
    required String languageCode,
    required String body,
    required DateTime fetchedAt,
    required DateTime openedAt,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       pageId = Value(pageId),
       languageCode = Value(languageCode),
       body = Value(body),
       fetchedAt = Value(fetchedAt),
       openedAt = Value(openedAt);
  static Insertable<KeptCatalogPageRow> custom({
    Expression<String>? kind,
    Expression<String>? pageId,
    Expression<String>? languageCode,
    Expression<String>? body,
    Expression<DateTime>? fetchedAt,
    Expression<DateTime>? openedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (pageId != null) 'page_id': pageId,
      if (languageCode != null) 'language_code': languageCode,
      if (body != null) 'body': body,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (openedAt != null) 'opened_at': openedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeptCatalogPageEntriesCompanion copyWith({
    Value<String>? kind,
    Value<String>? pageId,
    Value<String>? languageCode,
    Value<String>? body,
    Value<DateTime>? fetchedAt,
    Value<DateTime>? openedAt,
    Value<int>? rowid,
  }) {
    return KeptCatalogPageEntriesCompanion(
      kind: kind ?? this.kind,
      pageId: pageId ?? this.pageId,
      languageCode: languageCode ?? this.languageCode,
      body: body ?? this.body,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      openedAt: openedAt ?? this.openedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (pageId.present) {
      map['page_id'] = Variable<String>(pageId.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeptCatalogPageEntriesCompanion(')
          ..write('kind: $kind, ')
          ..write('pageId: $pageId, ')
          ..write('languageCode: $languageCode, ')
          ..write('body: $body, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('openedAt: $openedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$SpaceDatabase extends GeneratedDatabase {
  _$SpaceDatabase(QueryExecutor e) : super(e);
  $SpaceDatabaseManager get managers => $SpaceDatabaseManager(this);
  late final $SpaceSettingsTable spaceSettings = $SpaceSettingsTable(this);
  late final $RecentSearchEntriesTable recentSearchEntries =
      $RecentSearchEntriesTable(this);
  late final $KeptSearchResultEntriesTable keptSearchResultEntries =
      $KeptSearchResultEntriesTable(this);
  late final $KeptCatalogPageEntriesTable keptCatalogPageEntries =
      $KeptCatalogPageEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    spaceSettings,
    recentSearchEntries,
    keptSearchResultEntries,
    keptCatalogPageEntries,
  ];
}

typedef $$SpaceSettingsTableCreateCompanionBuilder =
    SpaceSettingsCompanion Function({
      required String name,
      required String value,
      Value<int> rowid,
    });
typedef $$SpaceSettingsTableUpdateCompanionBuilder =
    SpaceSettingsCompanion Function({
      Value<String> name,
      Value<String> value,
      Value<int> rowid,
    });

class $$SpaceSettingsTableFilterComposer
    extends Composer<_$SpaceDatabase, $SpaceSettingsTable> {
  $$SpaceSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpaceSettingsTableOrderingComposer
    extends Composer<_$SpaceDatabase, $SpaceSettingsTable> {
  $$SpaceSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpaceSettingsTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $SpaceSettingsTable> {
  $$SpaceSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SpaceSettingsTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $SpaceSettingsTable,
          SpaceSetting,
          $$SpaceSettingsTableFilterComposer,
          $$SpaceSettingsTableOrderingComposer,
          $$SpaceSettingsTableAnnotationComposer,
          $$SpaceSettingsTableCreateCompanionBuilder,
          $$SpaceSettingsTableUpdateCompanionBuilder,
          (
            SpaceSetting,
            BaseReferences<_$SpaceDatabase, $SpaceSettingsTable, SpaceSetting>,
          ),
          SpaceSetting,
          PrefetchHooks Function()
        > {
  $$SpaceSettingsTableTableManager(
    _$SpaceDatabase db,
    $SpaceSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpaceSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpaceSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpaceSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SpaceSettingsCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SpaceSettingsCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpaceSettingsTable, SpaceSetting>(table),
                  BaseReferences<
                    _$SpaceDatabase,
                    $SpaceSettingsTable,
                    SpaceSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SpaceSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $SpaceSettingsTable,
      SpaceSetting,
      $$SpaceSettingsTableFilterComposer,
      $$SpaceSettingsTableOrderingComposer,
      $$SpaceSettingsTableAnnotationComposer,
      $$SpaceSettingsTableCreateCompanionBuilder,
      $$SpaceSettingsTableUpdateCompanionBuilder,
      (
        SpaceSetting,
        BaseReferences<_$SpaceDatabase, $SpaceSettingsTable, SpaceSetting>,
      ),
      SpaceSetting,
      PrefetchHooks Function()
    >;
typedef $$RecentSearchEntriesTableCreateCompanionBuilder =
    RecentSearchEntriesCompanion Function({
      Value<int> position,
      required String searchText,
      required String folded,
    });
typedef $$RecentSearchEntriesTableUpdateCompanionBuilder =
    RecentSearchEntriesCompanion Function({
      Value<int> position,
      Value<String> searchText,
      Value<String> folded,
    });

class $$RecentSearchEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $RecentSearchEntriesTable> {
  $$RecentSearchEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folded => $composableBuilder(
    column: $table.folded,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecentSearchEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $RecentSearchEntriesTable> {
  $$RecentSearchEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folded => $composableBuilder(
    column: $table.folded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecentSearchEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $RecentSearchEntriesTable> {
  $$RecentSearchEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get folded =>
      $composableBuilder(column: $table.folded, builder: (column) => column);
}

class $$RecentSearchEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $RecentSearchEntriesTable,
          RecentSearchRow,
          $$RecentSearchEntriesTableFilterComposer,
          $$RecentSearchEntriesTableOrderingComposer,
          $$RecentSearchEntriesTableAnnotationComposer,
          $$RecentSearchEntriesTableCreateCompanionBuilder,
          $$RecentSearchEntriesTableUpdateCompanionBuilder,
          (
            RecentSearchRow,
            BaseReferences<
              _$SpaceDatabase,
              $RecentSearchEntriesTable,
              RecentSearchRow
            >,
          ),
          RecentSearchRow,
          PrefetchHooks Function()
        > {
  $$RecentSearchEntriesTableTableManager(
    _$SpaceDatabase db,
    $RecentSearchEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecentSearchEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecentSearchEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RecentSearchEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> position = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<String> folded = const Value.absent(),
              }) => RecentSearchEntriesCompanion(
                position: position,
                searchText: searchText,
                folded: folded,
              ),
          createCompanionCallback:
              ({
                Value<int> position = const Value.absent(),
                required String searchText,
                required String folded,
              }) => RecentSearchEntriesCompanion.insert(
                position: position,
                searchText: searchText,
                folded: folded,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecentSearchEntriesTable, RecentSearchRow>(
                    table,
                  ),
                  BaseReferences<
                    _$SpaceDatabase,
                    $RecentSearchEntriesTable,
                    RecentSearchRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecentSearchEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $RecentSearchEntriesTable,
      RecentSearchRow,
      $$RecentSearchEntriesTableFilterComposer,
      $$RecentSearchEntriesTableOrderingComposer,
      $$RecentSearchEntriesTableAnnotationComposer,
      $$RecentSearchEntriesTableCreateCompanionBuilder,
      $$RecentSearchEntriesTableUpdateCompanionBuilder,
      (
        RecentSearchRow,
        BaseReferences<
          _$SpaceDatabase,
          $RecentSearchEntriesTable,
          RecentSearchRow
        >,
      ),
      RecentSearchRow,
      PrefetchHooks Function()
    >;
typedef $$KeptSearchResultEntriesTableCreateCompanionBuilder =
    KeptSearchResultEntriesCompanion Function({
      required String folded,
      required String filter,
      required String languageCode,
      required DateTime keptAt,
      required String results,
      Value<int> rowid,
    });
typedef $$KeptSearchResultEntriesTableUpdateCompanionBuilder =
    KeptSearchResultEntriesCompanion Function({
      Value<String> folded,
      Value<String> filter,
      Value<String> languageCode,
      Value<DateTime> keptAt,
      Value<String> results,
      Value<int> rowid,
    });

class $$KeptSearchResultEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $KeptSearchResultEntriesTable> {
  $$KeptSearchResultEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get folded => $composableBuilder(
    column: $table.folded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filter => $composableBuilder(
    column: $table.filter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get keptAt => $composableBuilder(
    column: $table.keptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get results => $composableBuilder(
    column: $table.results,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KeptSearchResultEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $KeptSearchResultEntriesTable> {
  $$KeptSearchResultEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get folded => $composableBuilder(
    column: $table.folded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filter => $composableBuilder(
    column: $table.filter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get keptAt => $composableBuilder(
    column: $table.keptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get results => $composableBuilder(
    column: $table.results,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KeptSearchResultEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $KeptSearchResultEntriesTable> {
  $$KeptSearchResultEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get folded =>
      $composableBuilder(column: $table.folded, builder: (column) => column);

  GeneratedColumn<String> get filter =>
      $composableBuilder(column: $table.filter, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get keptAt =>
      $composableBuilder(column: $table.keptAt, builder: (column) => column);

  GeneratedColumn<String> get results =>
      $composableBuilder(column: $table.results, builder: (column) => column);
}

class $$KeptSearchResultEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $KeptSearchResultEntriesTable,
          KeptSearchResultRow,
          $$KeptSearchResultEntriesTableFilterComposer,
          $$KeptSearchResultEntriesTableOrderingComposer,
          $$KeptSearchResultEntriesTableAnnotationComposer,
          $$KeptSearchResultEntriesTableCreateCompanionBuilder,
          $$KeptSearchResultEntriesTableUpdateCompanionBuilder,
          (
            KeptSearchResultRow,
            BaseReferences<
              _$SpaceDatabase,
              $KeptSearchResultEntriesTable,
              KeptSearchResultRow
            >,
          ),
          KeptSearchResultRow,
          PrefetchHooks Function()
        > {
  $$KeptSearchResultEntriesTableTableManager(
    _$SpaceDatabase db,
    $KeptSearchResultEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeptSearchResultEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$KeptSearchResultEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$KeptSearchResultEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> folded = const Value.absent(),
                Value<String> filter = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<DateTime> keptAt = const Value.absent(),
                Value<String> results = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeptSearchResultEntriesCompanion(
                folded: folded,
                filter: filter,
                languageCode: languageCode,
                keptAt: keptAt,
                results: results,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String folded,
                required String filter,
                required String languageCode,
                required DateTime keptAt,
                required String results,
                Value<int> rowid = const Value.absent(),
              }) => KeptSearchResultEntriesCompanion.insert(
                folded: folded,
                filter: filter,
                languageCode: languageCode,
                keptAt: keptAt,
                results: results,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $KeptSearchResultEntriesTable,
                    KeptSearchResultRow
                  >(table),
                  BaseReferences<
                    _$SpaceDatabase,
                    $KeptSearchResultEntriesTable,
                    KeptSearchResultRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KeptSearchResultEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $KeptSearchResultEntriesTable,
      KeptSearchResultRow,
      $$KeptSearchResultEntriesTableFilterComposer,
      $$KeptSearchResultEntriesTableOrderingComposer,
      $$KeptSearchResultEntriesTableAnnotationComposer,
      $$KeptSearchResultEntriesTableCreateCompanionBuilder,
      $$KeptSearchResultEntriesTableUpdateCompanionBuilder,
      (
        KeptSearchResultRow,
        BaseReferences<
          _$SpaceDatabase,
          $KeptSearchResultEntriesTable,
          KeptSearchResultRow
        >,
      ),
      KeptSearchResultRow,
      PrefetchHooks Function()
    >;
typedef $$KeptCatalogPageEntriesTableCreateCompanionBuilder =
    KeptCatalogPageEntriesCompanion Function({
      required String kind,
      required String pageId,
      required String languageCode,
      required String body,
      required DateTime fetchedAt,
      required DateTime openedAt,
      Value<int> rowid,
    });
typedef $$KeptCatalogPageEntriesTableUpdateCompanionBuilder =
    KeptCatalogPageEntriesCompanion Function({
      Value<String> kind,
      Value<String> pageId,
      Value<String> languageCode,
      Value<String> body,
      Value<DateTime> fetchedAt,
      Value<DateTime> openedAt,
      Value<int> rowid,
    });

class $$KeptCatalogPageEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $KeptCatalogPageEntriesTable> {
  $$KeptCatalogPageEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pageId => $composableBuilder(
    column: $table.pageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KeptCatalogPageEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $KeptCatalogPageEntriesTable> {
  $$KeptCatalogPageEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pageId => $composableBuilder(
    column: $table.pageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KeptCatalogPageEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $KeptCatalogPageEntriesTable> {
  $$KeptCatalogPageEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get pageId =>
      $composableBuilder(column: $table.pageId, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);
}

class $$KeptCatalogPageEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $KeptCatalogPageEntriesTable,
          KeptCatalogPageRow,
          $$KeptCatalogPageEntriesTableFilterComposer,
          $$KeptCatalogPageEntriesTableOrderingComposer,
          $$KeptCatalogPageEntriesTableAnnotationComposer,
          $$KeptCatalogPageEntriesTableCreateCompanionBuilder,
          $$KeptCatalogPageEntriesTableUpdateCompanionBuilder,
          (
            KeptCatalogPageRow,
            BaseReferences<
              _$SpaceDatabase,
              $KeptCatalogPageEntriesTable,
              KeptCatalogPageRow
            >,
          ),
          KeptCatalogPageRow,
          PrefetchHooks Function()
        > {
  $$KeptCatalogPageEntriesTableTableManager(
    _$SpaceDatabase db,
    $KeptCatalogPageEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeptCatalogPageEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$KeptCatalogPageEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$KeptCatalogPageEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> pageId = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<DateTime> openedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeptCatalogPageEntriesCompanion(
                kind: kind,
                pageId: pageId,
                languageCode: languageCode,
                body: body,
                fetchedAt: fetchedAt,
                openedAt: openedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String pageId,
                required String languageCode,
                required String body,
                required DateTime fetchedAt,
                required DateTime openedAt,
                Value<int> rowid = const Value.absent(),
              }) => KeptCatalogPageEntriesCompanion.insert(
                kind: kind,
                pageId: pageId,
                languageCode: languageCode,
                body: body,
                fetchedAt: fetchedAt,
                openedAt: openedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeptCatalogPageEntriesTable, KeptCatalogPageRow>(
                    table,
                  ),
                  BaseReferences<
                    _$SpaceDatabase,
                    $KeptCatalogPageEntriesTable,
                    KeptCatalogPageRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KeptCatalogPageEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $KeptCatalogPageEntriesTable,
      KeptCatalogPageRow,
      $$KeptCatalogPageEntriesTableFilterComposer,
      $$KeptCatalogPageEntriesTableOrderingComposer,
      $$KeptCatalogPageEntriesTableAnnotationComposer,
      $$KeptCatalogPageEntriesTableCreateCompanionBuilder,
      $$KeptCatalogPageEntriesTableUpdateCompanionBuilder,
      (
        KeptCatalogPageRow,
        BaseReferences<
          _$SpaceDatabase,
          $KeptCatalogPageEntriesTable,
          KeptCatalogPageRow
        >,
      ),
      KeptCatalogPageRow,
      PrefetchHooks Function()
    >;

class $SpaceDatabaseManager {
  final _$SpaceDatabase _db;
  $SpaceDatabaseManager(this._db);
  $$SpaceSettingsTableTableManager get spaceSettings =>
      $$SpaceSettingsTableTableManager(_db, _db.spaceSettings);
  $$RecentSearchEntriesTableTableManager get recentSearchEntries =>
      $$RecentSearchEntriesTableTableManager(_db, _db.recentSearchEntries);
  $$KeptSearchResultEntriesTableTableManager get keptSearchResultEntries =>
      $$KeptSearchResultEntriesTableTableManager(
        _db,
        _db.keptSearchResultEntries,
      );
  $$KeptCatalogPageEntriesTableTableManager get keptCatalogPageEntries =>
      $$KeptCatalogPageEntriesTableTableManager(
        _db,
        _db.keptCatalogPageEntries,
      );
}
