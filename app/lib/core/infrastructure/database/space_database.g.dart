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

class $LibraryPlaylistEntriesTable extends LibraryPlaylistEntries
    with TableInfo<$LibraryPlaylistEntriesTable, LibraryPlaylistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryPlaylistEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _trackCountMeta = const VerificationMeta(
    'trackCount',
  );
  @override
  late final GeneratedColumn<int> trackCount = GeneratedColumn<int>(
    'track_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artworkMeta = const VerificationMeta(
    'artwork',
  );
  @override
  late final GeneratedColumn<String> artwork = GeneratedColumn<String>(
    'artwork',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    playlistId,
    position,
    title,
    trackCount,
    visibility,
    artwork,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_playlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryPlaylistRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('track_count')) {
      context.handle(
        _trackCountMeta,
        trackCount.isAcceptableOrUnknown(data['track_count']!, _trackCountMeta),
      );
    } else if (isInserting) {
      context.missing(_trackCountMeta);
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    } else if (isInserting) {
      context.missing(_visibilityMeta);
    }
    if (data.containsKey('artwork')) {
      context.handle(
        _artworkMeta,
        artwork.isAcceptableOrUnknown(data['artwork']!, _artworkMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playlistId};
  @override
  LibraryPlaylistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryPlaylistRow(
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      trackCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_count'],
      )!,
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      artwork: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork'],
      ),
    );
  }

  @override
  $LibraryPlaylistEntriesTable createAlias(String alias) {
    return $LibraryPlaylistEntriesTable(attachedDatabase, alias);
  }
}

class LibraryPlaylistRow extends DataClass
    implements Insertable<LibraryPlaylistRow> {
  final String playlistId;

  /// Rang dans la bibliothèque, à partir de 0.
  final int position;
  final String title;
  final int trackCount;

  /// `public`, `unlisted` ou `private`.
  final String visibility;
  final String? artwork;
  const LibraryPlaylistRow({
    required this.playlistId,
    required this.position,
    required this.title,
    required this.trackCount,
    required this.visibility,
    this.artwork,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['playlist_id'] = Variable<String>(playlistId);
    map['position'] = Variable<int>(position);
    map['title'] = Variable<String>(title);
    map['track_count'] = Variable<int>(trackCount);
    map['visibility'] = Variable<String>(visibility);
    if (!nullToAbsent || artwork != null) {
      map['artwork'] = Variable<String>(artwork);
    }
    return map;
  }

  LibraryPlaylistEntriesCompanion toCompanion(bool nullToAbsent) {
    return LibraryPlaylistEntriesCompanion(
      playlistId: Value(playlistId),
      position: Value(position),
      title: Value(title),
      trackCount: Value(trackCount),
      visibility: Value(visibility),
      artwork: artwork == null && nullToAbsent
          ? const Value.absent()
          : Value(artwork),
    );
  }

  factory LibraryPlaylistRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryPlaylistRow(
      playlistId: serializer.fromJson<String>(json['playlistId']),
      position: serializer.fromJson<int>(json['position']),
      title: serializer.fromJson<String>(json['title']),
      trackCount: serializer.fromJson<int>(json['trackCount']),
      visibility: serializer.fromJson<String>(json['visibility']),
      artwork: serializer.fromJson<String?>(json['artwork']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playlistId': serializer.toJson<String>(playlistId),
      'position': serializer.toJson<int>(position),
      'title': serializer.toJson<String>(title),
      'trackCount': serializer.toJson<int>(trackCount),
      'visibility': serializer.toJson<String>(visibility),
      'artwork': serializer.toJson<String?>(artwork),
    };
  }

  LibraryPlaylistRow copyWith({
    String? playlistId,
    int? position,
    String? title,
    int? trackCount,
    String? visibility,
    Value<String?> artwork = const Value.absent(),
  }) => LibraryPlaylistRow(
    playlistId: playlistId ?? this.playlistId,
    position: position ?? this.position,
    title: title ?? this.title,
    trackCount: trackCount ?? this.trackCount,
    visibility: visibility ?? this.visibility,
    artwork: artwork.present ? artwork.value : this.artwork,
  );
  LibraryPlaylistRow copyWithCompanion(LibraryPlaylistEntriesCompanion data) {
    return LibraryPlaylistRow(
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      position: data.position.present ? data.position.value : this.position,
      title: data.title.present ? data.title.value : this.title,
      trackCount: data.trackCount.present
          ? data.trackCount.value
          : this.trackCount,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      artwork: data.artwork.present ? data.artwork.value : this.artwork,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryPlaylistRow(')
          ..write('playlistId: $playlistId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('trackCount: $trackCount, ')
          ..write('visibility: $visibility, ')
          ..write('artwork: $artwork')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(playlistId, position, title, trackCount, visibility, artwork);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryPlaylistRow &&
          other.playlistId == this.playlistId &&
          other.position == this.position &&
          other.title == this.title &&
          other.trackCount == this.trackCount &&
          other.visibility == this.visibility &&
          other.artwork == this.artwork);
}

class LibraryPlaylistEntriesCompanion
    extends UpdateCompanion<LibraryPlaylistRow> {
  final Value<String> playlistId;
  final Value<int> position;
  final Value<String> title;
  final Value<int> trackCount;
  final Value<String> visibility;
  final Value<String?> artwork;
  final Value<int> rowid;
  const LibraryPlaylistEntriesCompanion({
    this.playlistId = const Value.absent(),
    this.position = const Value.absent(),
    this.title = const Value.absent(),
    this.trackCount = const Value.absent(),
    this.visibility = const Value.absent(),
    this.artwork = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibraryPlaylistEntriesCompanion.insert({
    required String playlistId,
    required int position,
    required String title,
    required int trackCount,
    required String visibility,
    this.artwork = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : playlistId = Value(playlistId),
       position = Value(position),
       title = Value(title),
       trackCount = Value(trackCount),
       visibility = Value(visibility);
  static Insertable<LibraryPlaylistRow> custom({
    Expression<String>? playlistId,
    Expression<int>? position,
    Expression<String>? title,
    Expression<int>? trackCount,
    Expression<String>? visibility,
    Expression<String>? artwork,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playlistId != null) 'playlist_id': playlistId,
      if (position != null) 'position': position,
      if (title != null) 'title': title,
      if (trackCount != null) 'track_count': trackCount,
      if (visibility != null) 'visibility': visibility,
      if (artwork != null) 'artwork': artwork,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibraryPlaylistEntriesCompanion copyWith({
    Value<String>? playlistId,
    Value<int>? position,
    Value<String>? title,
    Value<int>? trackCount,
    Value<String>? visibility,
    Value<String?>? artwork,
    Value<int>? rowid,
  }) {
    return LibraryPlaylistEntriesCompanion(
      playlistId: playlistId ?? this.playlistId,
      position: position ?? this.position,
      title: title ?? this.title,
      trackCount: trackCount ?? this.trackCount,
      visibility: visibility ?? this.visibility,
      artwork: artwork ?? this.artwork,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (trackCount.present) {
      map['track_count'] = Variable<int>(trackCount.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (artwork.present) {
      map['artwork'] = Variable<String>(artwork.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryPlaylistEntriesCompanion(')
          ..write('playlistId: $playlistId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('trackCount: $trackCount, ')
          ..write('visibility: $visibility, ')
          ..write('artwork: $artwork, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LikedTrackEntriesTable extends LikedTrackEntries
    with TableInfo<$LikedTrackEntriesTable, LikedTrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LikedTrackEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _artistsMeta = const VerificationMeta(
    'artists',
  );
  @override
  late final GeneratedColumn<String> artists = GeneratedColumn<String>(
    'artists',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  @override
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artworkMeta = const VerificationMeta(
    'artwork',
  );
  @override
  late final GeneratedColumn<String> artwork = GeneratedColumn<String>(
    'artwork',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    videoId,
    position,
    title,
    artists,
    album,
    durationSeconds,
    artwork,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'liked_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<LikedTrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artists')) {
      context.handle(
        _artistsMeta,
        artists.isAcceptableOrUnknown(data['artists']!, _artistsMeta),
      );
    } else if (isInserting) {
      context.missing(_artistsMeta);
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('artwork')) {
      context.handle(
        _artworkMeta,
        artwork.isAcceptableOrUnknown(data['artwork']!, _artworkMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {videoId};
  @override
  LikedTrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LikedTrackRow(
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artists: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artists'],
      )!,
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      artwork: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork'],
      ),
    );
  }

  @override
  $LikedTrackEntriesTable createAlias(String alias) {
    return $LikedTrackEntriesTable(attachedDatabase, alias);
  }
}

class LikedTrackRow extends DataClass implements Insertable<LikedTrackRow> {
  final String videoId;

  /// Rang dans la bibliothèque, à partir de 0.
  final int position;
  final String title;

  /// Artistes crédités, en JSON : `[{"name": …, "pageId": …}]`.
  final String artists;

  /// Album, en JSON comme un artiste ; absent pour un clip, ou tant que
  /// YouTube Music ne le connaît pas (ADR 0027).
  final String? album;
  final int? durationSeconds;
  final String? artwork;
  const LikedTrackRow({
    required this.videoId,
    required this.position,
    required this.title,
    required this.artists,
    this.album,
    this.durationSeconds,
    this.artwork,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['video_id'] = Variable<String>(videoId);
    map['position'] = Variable<int>(position);
    map['title'] = Variable<String>(title);
    map['artists'] = Variable<String>(artists);
    if (!nullToAbsent || album != null) {
      map['album'] = Variable<String>(album);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || artwork != null) {
      map['artwork'] = Variable<String>(artwork);
    }
    return map;
  }

  LikedTrackEntriesCompanion toCompanion(bool nullToAbsent) {
    return LikedTrackEntriesCompanion(
      videoId: Value(videoId),
      position: Value(position),
      title: Value(title),
      artists: Value(artists),
      album: album == null && nullToAbsent
          ? const Value.absent()
          : Value(album),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      artwork: artwork == null && nullToAbsent
          ? const Value.absent()
          : Value(artwork),
    );
  }

  factory LikedTrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LikedTrackRow(
      videoId: serializer.fromJson<String>(json['videoId']),
      position: serializer.fromJson<int>(json['position']),
      title: serializer.fromJson<String>(json['title']),
      artists: serializer.fromJson<String>(json['artists']),
      album: serializer.fromJson<String?>(json['album']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      artwork: serializer.fromJson<String?>(json['artwork']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'videoId': serializer.toJson<String>(videoId),
      'position': serializer.toJson<int>(position),
      'title': serializer.toJson<String>(title),
      'artists': serializer.toJson<String>(artists),
      'album': serializer.toJson<String?>(album),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'artwork': serializer.toJson<String?>(artwork),
    };
  }

  LikedTrackRow copyWith({
    String? videoId,
    int? position,
    String? title,
    String? artists,
    Value<String?> album = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<String?> artwork = const Value.absent(),
  }) => LikedTrackRow(
    videoId: videoId ?? this.videoId,
    position: position ?? this.position,
    title: title ?? this.title,
    artists: artists ?? this.artists,
    album: album.present ? album.value : this.album,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    artwork: artwork.present ? artwork.value : this.artwork,
  );
  LikedTrackRow copyWithCompanion(LikedTrackEntriesCompanion data) {
    return LikedTrackRow(
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      position: data.position.present ? data.position.value : this.position,
      title: data.title.present ? data.title.value : this.title,
      artists: data.artists.present ? data.artists.value : this.artists,
      album: data.album.present ? data.album.value : this.album,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      artwork: data.artwork.present ? data.artwork.value : this.artwork,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LikedTrackRow(')
          ..write('videoId: $videoId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('artists: $artists, ')
          ..write('album: $album, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('artwork: $artwork')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    videoId,
    position,
    title,
    artists,
    album,
    durationSeconds,
    artwork,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LikedTrackRow &&
          other.videoId == this.videoId &&
          other.position == this.position &&
          other.title == this.title &&
          other.artists == this.artists &&
          other.album == this.album &&
          other.durationSeconds == this.durationSeconds &&
          other.artwork == this.artwork);
}

class LikedTrackEntriesCompanion extends UpdateCompanion<LikedTrackRow> {
  final Value<String> videoId;
  final Value<int> position;
  final Value<String> title;
  final Value<String> artists;
  final Value<String?> album;
  final Value<int?> durationSeconds;
  final Value<String?> artwork;
  final Value<int> rowid;
  const LikedTrackEntriesCompanion({
    this.videoId = const Value.absent(),
    this.position = const Value.absent(),
    this.title = const Value.absent(),
    this.artists = const Value.absent(),
    this.album = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.artwork = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LikedTrackEntriesCompanion.insert({
    required String videoId,
    required int position,
    required String title,
    required String artists,
    this.album = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.artwork = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : videoId = Value(videoId),
       position = Value(position),
       title = Value(title),
       artists = Value(artists);
  static Insertable<LikedTrackRow> custom({
    Expression<String>? videoId,
    Expression<int>? position,
    Expression<String>? title,
    Expression<String>? artists,
    Expression<String>? album,
    Expression<int>? durationSeconds,
    Expression<String>? artwork,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (videoId != null) 'video_id': videoId,
      if (position != null) 'position': position,
      if (title != null) 'title': title,
      if (artists != null) 'artists': artists,
      if (album != null) 'album': album,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (artwork != null) 'artwork': artwork,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LikedTrackEntriesCompanion copyWith({
    Value<String>? videoId,
    Value<int>? position,
    Value<String>? title,
    Value<String>? artists,
    Value<String?>? album,
    Value<int?>? durationSeconds,
    Value<String?>? artwork,
    Value<int>? rowid,
  }) {
    return LikedTrackEntriesCompanion(
      videoId: videoId ?? this.videoId,
      position: position ?? this.position,
      title: title ?? this.title,
      artists: artists ?? this.artists,
      album: album ?? this.album,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      artwork: artwork ?? this.artwork,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artists.present) {
      map['artists'] = Variable<String>(artists.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (artwork.present) {
      map['artwork'] = Variable<String>(artwork.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LikedTrackEntriesCompanion(')
          ..write('videoId: $videoId, ')
          ..write('position: $position, ')
          ..write('title: $title, ')
          ..write('artists: $artists, ')
          ..write('album: $album, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('artwork: $artwork, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KeptPlaylistEntriesTable extends KeptPlaylistEntries
    with TableInfo<$KeptPlaylistEntriesTable, KeptPlaylistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeptPlaylistEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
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
  static const VerificationMeta _trackCountMeta = const VerificationMeta(
    'trackCount',
  );
  @override
  late final GeneratedColumn<int> trackCount = GeneratedColumn<int>(
    'track_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visibilityMeta = const VerificationMeta(
    'visibility',
  );
  @override
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
    'visibility',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artworkMeta = const VerificationMeta(
    'artwork',
  );
  @override
  late final GeneratedColumn<String> artwork = GeneratedColumn<String>(
    'artwork',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<String> syncedAt = GeneratedColumn<String>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    playlistId,
    title,
    trackCount,
    visibility,
    artwork,
    description,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kept_playlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeptPlaylistRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('track_count')) {
      context.handle(
        _trackCountMeta,
        trackCount.isAcceptableOrUnknown(data['track_count']!, _trackCountMeta),
      );
    } else if (isInserting) {
      context.missing(_trackCountMeta);
    }
    if (data.containsKey('visibility')) {
      context.handle(
        _visibilityMeta,
        visibility.isAcceptableOrUnknown(data['visibility']!, _visibilityMeta),
      );
    } else if (isInserting) {
      context.missing(_visibilityMeta);
    }
    if (data.containsKey('artwork')) {
      context.handle(
        _artworkMeta,
        artwork.isAcceptableOrUnknown(data['artwork']!, _artworkMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playlistId};
  @override
  KeptPlaylistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeptPlaylistRow(
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      trackCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_count'],
      )!,
      visibility: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visibility'],
      )!,
      artwork: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $KeptPlaylistEntriesTable createAlias(String alias) {
    return $KeptPlaylistEntriesTable(attachedDatabase, alias);
  }
}

class KeptPlaylistRow extends DataClass implements Insertable<KeptPlaylistRow> {
  final String playlistId;
  final String title;
  final int trackCount;

  /// `public`, `unlisted` ou `private`.
  final String visibility;
  final String? artwork;

  /// Vide si elle n'en a pas ; `null` tant qu'elle n'est pas connue.
  final String? description;

  /// Fin de la dernière synchronisation réussie, ISO 8601 en UTC.
  final String syncedAt;
  const KeptPlaylistRow({
    required this.playlistId,
    required this.title,
    required this.trackCount,
    required this.visibility,
    this.artwork,
    this.description,
    required this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['playlist_id'] = Variable<String>(playlistId);
    map['title'] = Variable<String>(title);
    map['track_count'] = Variable<int>(trackCount);
    map['visibility'] = Variable<String>(visibility);
    if (!nullToAbsent || artwork != null) {
      map['artwork'] = Variable<String>(artwork);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['synced_at'] = Variable<String>(syncedAt);
    return map;
  }

  KeptPlaylistEntriesCompanion toCompanion(bool nullToAbsent) {
    return KeptPlaylistEntriesCompanion(
      playlistId: Value(playlistId),
      title: Value(title),
      trackCount: Value(trackCount),
      visibility: Value(visibility),
      artwork: artwork == null && nullToAbsent
          ? const Value.absent()
          : Value(artwork),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      syncedAt: Value(syncedAt),
    );
  }

  factory KeptPlaylistRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeptPlaylistRow(
      playlistId: serializer.fromJson<String>(json['playlistId']),
      title: serializer.fromJson<String>(json['title']),
      trackCount: serializer.fromJson<int>(json['trackCount']),
      visibility: serializer.fromJson<String>(json['visibility']),
      artwork: serializer.fromJson<String?>(json['artwork']),
      description: serializer.fromJson<String?>(json['description']),
      syncedAt: serializer.fromJson<String>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playlistId': serializer.toJson<String>(playlistId),
      'title': serializer.toJson<String>(title),
      'trackCount': serializer.toJson<int>(trackCount),
      'visibility': serializer.toJson<String>(visibility),
      'artwork': serializer.toJson<String?>(artwork),
      'description': serializer.toJson<String?>(description),
      'syncedAt': serializer.toJson<String>(syncedAt),
    };
  }

  KeptPlaylistRow copyWith({
    String? playlistId,
    String? title,
    int? trackCount,
    String? visibility,
    Value<String?> artwork = const Value.absent(),
    Value<String?> description = const Value.absent(),
    String? syncedAt,
  }) => KeptPlaylistRow(
    playlistId: playlistId ?? this.playlistId,
    title: title ?? this.title,
    trackCount: trackCount ?? this.trackCount,
    visibility: visibility ?? this.visibility,
    artwork: artwork.present ? artwork.value : this.artwork,
    description: description.present ? description.value : this.description,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  KeptPlaylistRow copyWithCompanion(KeptPlaylistEntriesCompanion data) {
    return KeptPlaylistRow(
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      title: data.title.present ? data.title.value : this.title,
      trackCount: data.trackCount.present
          ? data.trackCount.value
          : this.trackCount,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
      artwork: data.artwork.present ? data.artwork.value : this.artwork,
      description: data.description.present
          ? data.description.value
          : this.description,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeptPlaylistRow(')
          ..write('playlistId: $playlistId, ')
          ..write('title: $title, ')
          ..write('trackCount: $trackCount, ')
          ..write('visibility: $visibility, ')
          ..write('artwork: $artwork, ')
          ..write('description: $description, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    playlistId,
    title,
    trackCount,
    visibility,
    artwork,
    description,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeptPlaylistRow &&
          other.playlistId == this.playlistId &&
          other.title == this.title &&
          other.trackCount == this.trackCount &&
          other.visibility == this.visibility &&
          other.artwork == this.artwork &&
          other.description == this.description &&
          other.syncedAt == this.syncedAt);
}

class KeptPlaylistEntriesCompanion extends UpdateCompanion<KeptPlaylistRow> {
  final Value<String> playlistId;
  final Value<String> title;
  final Value<int> trackCount;
  final Value<String> visibility;
  final Value<String?> artwork;
  final Value<String?> description;
  final Value<String> syncedAt;
  final Value<int> rowid;
  const KeptPlaylistEntriesCompanion({
    this.playlistId = const Value.absent(),
    this.title = const Value.absent(),
    this.trackCount = const Value.absent(),
    this.visibility = const Value.absent(),
    this.artwork = const Value.absent(),
    this.description = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KeptPlaylistEntriesCompanion.insert({
    required String playlistId,
    required String title,
    required int trackCount,
    required String visibility,
    this.artwork = const Value.absent(),
    this.description = const Value.absent(),
    required String syncedAt,
    this.rowid = const Value.absent(),
  }) : playlistId = Value(playlistId),
       title = Value(title),
       trackCount = Value(trackCount),
       visibility = Value(visibility),
       syncedAt = Value(syncedAt);
  static Insertable<KeptPlaylistRow> custom({
    Expression<String>? playlistId,
    Expression<String>? title,
    Expression<int>? trackCount,
    Expression<String>? visibility,
    Expression<String>? artwork,
    Expression<String>? description,
    Expression<String>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playlistId != null) 'playlist_id': playlistId,
      if (title != null) 'title': title,
      if (trackCount != null) 'track_count': trackCount,
      if (visibility != null) 'visibility': visibility,
      if (artwork != null) 'artwork': artwork,
      if (description != null) 'description': description,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KeptPlaylistEntriesCompanion copyWith({
    Value<String>? playlistId,
    Value<String>? title,
    Value<int>? trackCount,
    Value<String>? visibility,
    Value<String?>? artwork,
    Value<String?>? description,
    Value<String>? syncedAt,
    Value<int>? rowid,
  }) {
    return KeptPlaylistEntriesCompanion(
      playlistId: playlistId ?? this.playlistId,
      title: title ?? this.title,
      trackCount: trackCount ?? this.trackCount,
      visibility: visibility ?? this.visibility,
      artwork: artwork ?? this.artwork,
      description: description ?? this.description,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (trackCount.present) {
      map['track_count'] = Variable<int>(trackCount.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (artwork.present) {
      map['artwork'] = Variable<String>(artwork.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<String>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeptPlaylistEntriesCompanion(')
          ..write('playlistId: $playlistId, ')
          ..write('title: $title, ')
          ..write('trackCount: $trackCount, ')
          ..write('visibility: $visibility, ')
          ..write('artwork: $artwork, ')
          ..write('description: $description, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaylistTrackEntriesTable extends PlaylistTrackEntries
    with TableInfo<$PlaylistTrackEntriesTable, PlaylistTrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistTrackEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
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
  static const VerificationMeta _artistsMeta = const VerificationMeta(
    'artists',
  );
  @override
  late final GeneratedColumn<String> artists = GeneratedColumn<String>(
    'artists',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  @override
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artworkMeta = const VerificationMeta(
    'artwork',
  );
  @override
  late final GeneratedColumn<String> artwork = GeneratedColumn<String>(
    'artwork',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    playlistId,
    position,
    videoId,
    title,
    artists,
    album,
    durationSeconds,
    artwork,
    itemId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistTrackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artists')) {
      context.handle(
        _artistsMeta,
        artists.isAcceptableOrUnknown(data['artists']!, _artistsMeta),
      );
    } else if (isInserting) {
      context.missing(_artistsMeta);
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('artwork')) {
      context.handle(
        _artworkMeta,
        artwork.isAcceptableOrUnknown(data['artwork']!, _artworkMeta),
      );
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playlistId, position};
  @override
  PlaylistTrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistTrackRow(
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artists: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artists'],
      )!,
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      artwork: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork'],
      ),
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      ),
    );
  }

  @override
  $PlaylistTrackEntriesTable createAlias(String alias) {
    return $PlaylistTrackEntriesTable(attachedDatabase, alias);
  }
}

class PlaylistTrackRow extends DataClass
    implements Insertable<PlaylistTrackRow> {
  final String playlistId;

  /// Rang dans la playlist, à partir de 0.
  final int position;
  final String videoId;
  final String title;

  /// Artistes crédités, en JSON : `[{"name": …, "pageId": …}]`.
  final String artists;

  /// Album, en JSON comme un artiste ; absent pour un clip, ou tant que
  /// YouTube Music ne le connaît pas (ADR 0027).
  final String? album;
  final int? durationSeconds;
  final String? artwork;

  /// Ligne dans la playlist du compte, qui distingue les copies d'un titre ;
  /// absente tant que YouTube ne l'a pas donnée (US-PLAYLIST-03).
  final String? itemId;
  const PlaylistTrackRow({
    required this.playlistId,
    required this.position,
    required this.videoId,
    required this.title,
    required this.artists,
    this.album,
    this.durationSeconds,
    this.artwork,
    this.itemId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['playlist_id'] = Variable<String>(playlistId);
    map['position'] = Variable<int>(position);
    map['video_id'] = Variable<String>(videoId);
    map['title'] = Variable<String>(title);
    map['artists'] = Variable<String>(artists);
    if (!nullToAbsent || album != null) {
      map['album'] = Variable<String>(album);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || artwork != null) {
      map['artwork'] = Variable<String>(artwork);
    }
    if (!nullToAbsent || itemId != null) {
      map['item_id'] = Variable<String>(itemId);
    }
    return map;
  }

  PlaylistTrackEntriesCompanion toCompanion(bool nullToAbsent) {
    return PlaylistTrackEntriesCompanion(
      playlistId: Value(playlistId),
      position: Value(position),
      videoId: Value(videoId),
      title: Value(title),
      artists: Value(artists),
      album: album == null && nullToAbsent
          ? const Value.absent()
          : Value(album),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      artwork: artwork == null && nullToAbsent
          ? const Value.absent()
          : Value(artwork),
      itemId: itemId == null && nullToAbsent
          ? const Value.absent()
          : Value(itemId),
    );
  }

  factory PlaylistTrackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistTrackRow(
      playlistId: serializer.fromJson<String>(json['playlistId']),
      position: serializer.fromJson<int>(json['position']),
      videoId: serializer.fromJson<String>(json['videoId']),
      title: serializer.fromJson<String>(json['title']),
      artists: serializer.fromJson<String>(json['artists']),
      album: serializer.fromJson<String?>(json['album']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      artwork: serializer.fromJson<String?>(json['artwork']),
      itemId: serializer.fromJson<String?>(json['itemId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playlistId': serializer.toJson<String>(playlistId),
      'position': serializer.toJson<int>(position),
      'videoId': serializer.toJson<String>(videoId),
      'title': serializer.toJson<String>(title),
      'artists': serializer.toJson<String>(artists),
      'album': serializer.toJson<String?>(album),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'artwork': serializer.toJson<String?>(artwork),
      'itemId': serializer.toJson<String?>(itemId),
    };
  }

  PlaylistTrackRow copyWith({
    String? playlistId,
    int? position,
    String? videoId,
    String? title,
    String? artists,
    Value<String?> album = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<String?> artwork = const Value.absent(),
    Value<String?> itemId = const Value.absent(),
  }) => PlaylistTrackRow(
    playlistId: playlistId ?? this.playlistId,
    position: position ?? this.position,
    videoId: videoId ?? this.videoId,
    title: title ?? this.title,
    artists: artists ?? this.artists,
    album: album.present ? album.value : this.album,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    artwork: artwork.present ? artwork.value : this.artwork,
    itemId: itemId.present ? itemId.value : this.itemId,
  );
  PlaylistTrackRow copyWithCompanion(PlaylistTrackEntriesCompanion data) {
    return PlaylistTrackRow(
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      position: data.position.present ? data.position.value : this.position,
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      title: data.title.present ? data.title.value : this.title,
      artists: data.artists.present ? data.artists.value : this.artists,
      album: data.album.present ? data.album.value : this.album,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      artwork: data.artwork.present ? data.artwork.value : this.artwork,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistTrackRow(')
          ..write('playlistId: $playlistId, ')
          ..write('position: $position, ')
          ..write('videoId: $videoId, ')
          ..write('title: $title, ')
          ..write('artists: $artists, ')
          ..write('album: $album, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('artwork: $artwork, ')
          ..write('itemId: $itemId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    playlistId,
    position,
    videoId,
    title,
    artists,
    album,
    durationSeconds,
    artwork,
    itemId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistTrackRow &&
          other.playlistId == this.playlistId &&
          other.position == this.position &&
          other.videoId == this.videoId &&
          other.title == this.title &&
          other.artists == this.artists &&
          other.album == this.album &&
          other.durationSeconds == this.durationSeconds &&
          other.artwork == this.artwork &&
          other.itemId == this.itemId);
}

class PlaylistTrackEntriesCompanion extends UpdateCompanion<PlaylistTrackRow> {
  final Value<String> playlistId;
  final Value<int> position;
  final Value<String> videoId;
  final Value<String> title;
  final Value<String> artists;
  final Value<String?> album;
  final Value<int?> durationSeconds;
  final Value<String?> artwork;
  final Value<String?> itemId;
  final Value<int> rowid;
  const PlaylistTrackEntriesCompanion({
    this.playlistId = const Value.absent(),
    this.position = const Value.absent(),
    this.videoId = const Value.absent(),
    this.title = const Value.absent(),
    this.artists = const Value.absent(),
    this.album = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.artwork = const Value.absent(),
    this.itemId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistTrackEntriesCompanion.insert({
    required String playlistId,
    required int position,
    required String videoId,
    required String title,
    required String artists,
    this.album = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.artwork = const Value.absent(),
    this.itemId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : playlistId = Value(playlistId),
       position = Value(position),
       videoId = Value(videoId),
       title = Value(title),
       artists = Value(artists);
  static Insertable<PlaylistTrackRow> custom({
    Expression<String>? playlistId,
    Expression<int>? position,
    Expression<String>? videoId,
    Expression<String>? title,
    Expression<String>? artists,
    Expression<String>? album,
    Expression<int>? durationSeconds,
    Expression<String>? artwork,
    Expression<String>? itemId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playlistId != null) 'playlist_id': playlistId,
      if (position != null) 'position': position,
      if (videoId != null) 'video_id': videoId,
      if (title != null) 'title': title,
      if (artists != null) 'artists': artists,
      if (album != null) 'album': album,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (artwork != null) 'artwork': artwork,
      if (itemId != null) 'item_id': itemId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistTrackEntriesCompanion copyWith({
    Value<String>? playlistId,
    Value<int>? position,
    Value<String>? videoId,
    Value<String>? title,
    Value<String>? artists,
    Value<String?>? album,
    Value<int?>? durationSeconds,
    Value<String?>? artwork,
    Value<String?>? itemId,
    Value<int>? rowid,
  }) {
    return PlaylistTrackEntriesCompanion(
      playlistId: playlistId ?? this.playlistId,
      position: position ?? this.position,
      videoId: videoId ?? this.videoId,
      title: title ?? this.title,
      artists: artists ?? this.artists,
      album: album ?? this.album,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      artwork: artwork ?? this.artwork,
      itemId: itemId ?? this.itemId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artists.present) {
      map['artists'] = Variable<String>(artists.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (artwork.present) {
      map['artwork'] = Variable<String>(artwork.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistTrackEntriesCompanion(')
          ..write('playlistId: $playlistId, ')
          ..write('position: $position, ')
          ..write('videoId: $videoId, ')
          ..write('title: $title, ')
          ..write('artists: $artists, ')
          ..write('album: $album, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('artwork: $artwork, ')
          ..write('itemId: $itemId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingChangeEntriesTable extends PendingChangeEntries
    with TableInfo<$PendingChangeEntriesTable, PendingChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingChangeEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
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
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<String> nextAttemptAt = GeneratedColumn<String>(
    'next_attempt_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failedMeta = const VerificationMeta('failed');
  @override
  late final GeneratedColumn<bool> failed = GeneratedColumn<bool>(
    'failed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("failed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operation,
    target,
    payload,
    createdAt,
    attempts,
    nextAttemptAt,
    failed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptsMeta);
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('failed')) {
      context.handle(
        _failedMeta,
        failed.isAcceptableOrUnknown(data['failed']!, _failedMeta),
      );
    } else if (isInserting) {
      context.missing(_failedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingChangeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_attempt_at'],
      ),
      failed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}failed'],
      )!,
    );
  }

  @override
  $PendingChangeEntriesTable createAlias(String alias) {
    return $PendingChangeEntriesTable(attachedDatabase, alias);
  }
}

class PendingChangeRow extends DataClass
    implements Insertable<PendingChangeRow> {
  final String id;
  final String operation;
  final String target;
  final String payload;

  /// ISO 8601 en UTC.
  final String createdAt;
  final int attempts;

  /// ISO 8601 en UTC.
  final String? nextAttemptAt;
  final bool failed;
  const PendingChangeRow({
    required this.id,
    required this.operation,
    required this.target,
    required this.payload,
    required this.createdAt,
    required this.attempts,
    this.nextAttemptAt,
    required this.failed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['operation'] = Variable<String>(operation);
    map['target'] = Variable<String>(target);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<String>(createdAt);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<String>(nextAttemptAt);
    }
    map['failed'] = Variable<bool>(failed);
    return map;
  }

  PendingChangeEntriesCompanion toCompanion(bool nullToAbsent) {
    return PendingChangeEntriesCompanion(
      id: Value(id),
      operation: Value(operation),
      target: Value(target),
      payload: Value(payload),
      createdAt: Value(createdAt),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      failed: Value(failed),
    );
  }

  factory PendingChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingChangeRow(
      id: serializer.fromJson<String>(json['id']),
      operation: serializer.fromJson<String>(json['operation']),
      target: serializer.fromJson<String>(json['target']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<String?>(json['nextAttemptAt']),
      failed: serializer.fromJson<bool>(json['failed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'operation': serializer.toJson<String>(operation),
      'target': serializer.toJson<String>(target),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<String>(createdAt),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<String?>(nextAttemptAt),
      'failed': serializer.toJson<bool>(failed),
    };
  }

  PendingChangeRow copyWith({
    String? id,
    String? operation,
    String? target,
    String? payload,
    String? createdAt,
    int? attempts,
    Value<String?> nextAttemptAt = const Value.absent(),
    bool? failed,
  }) => PendingChangeRow(
    id: id ?? this.id,
    operation: operation ?? this.operation,
    target: target ?? this.target,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    failed: failed ?? this.failed,
  );
  PendingChangeRow copyWithCompanion(PendingChangeEntriesCompanion data) {
    return PendingChangeRow(
      id: data.id.present ? data.id.value : this.id,
      operation: data.operation.present ? data.operation.value : this.operation,
      target: data.target.present ? data.target.value : this.target,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      failed: data.failed.present ? data.failed.value : this.failed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingChangeRow(')
          ..write('id: $id, ')
          ..write('operation: $operation, ')
          ..write('target: $target, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('failed: $failed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    operation,
    target,
    payload,
    createdAt,
    attempts,
    nextAttemptAt,
    failed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingChangeRow &&
          other.id == this.id &&
          other.operation == this.operation &&
          other.target == this.target &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.failed == this.failed);
}

class PendingChangeEntriesCompanion extends UpdateCompanion<PendingChangeRow> {
  final Value<String> id;
  final Value<String> operation;
  final Value<String> target;
  final Value<String> payload;
  final Value<String> createdAt;
  final Value<int> attempts;
  final Value<String?> nextAttemptAt;
  final Value<bool> failed;
  final Value<int> rowid;
  const PendingChangeEntriesCompanion({
    this.id = const Value.absent(),
    this.operation = const Value.absent(),
    this.target = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.failed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingChangeEntriesCompanion.insert({
    required String id,
    required String operation,
    required String target,
    required String payload,
    required String createdAt,
    required int attempts,
    this.nextAttemptAt = const Value.absent(),
    required bool failed,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       operation = Value(operation),
       target = Value(target),
       payload = Value(payload),
       createdAt = Value(createdAt),
       attempts = Value(attempts),
       failed = Value(failed);
  static Insertable<PendingChangeRow> custom({
    Expression<String>? id,
    Expression<String>? operation,
    Expression<String>? target,
    Expression<String>? payload,
    Expression<String>? createdAt,
    Expression<int>? attempts,
    Expression<String>? nextAttemptAt,
    Expression<bool>? failed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operation != null) 'operation': operation,
      if (target != null) 'target': target,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (failed != null) 'failed': failed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingChangeEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? operation,
    Value<String>? target,
    Value<String>? payload,
    Value<String>? createdAt,
    Value<int>? attempts,
    Value<String?>? nextAttemptAt,
    Value<bool>? failed,
    Value<int>? rowid,
  }) {
    return PendingChangeEntriesCompanion(
      id: id ?? this.id,
      operation: operation ?? this.operation,
      target: target ?? this.target,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      failed: failed ?? this.failed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<String>(nextAttemptAt.value);
    }
    if (failed.present) {
      map['failed'] = Variable<bool>(failed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingChangeEntriesCompanion(')
          ..write('id: $id, ')
          ..write('operation: $operation, ')
          ..write('target: $target, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('failed: $failed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaylistImageEntriesTable extends PlaylistImageEntries
    with TableInfo<$PlaylistImageEntriesTable, PlaylistImageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistImageEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<Uint8List> image = GeneratedColumn<Uint8List>(
    'image',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [playlistId, image];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistImageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    } else if (isInserting) {
      context.missing(_imageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playlistId};
  @override
  PlaylistImageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistImageRow(
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}image'],
      )!,
    );
  }

  @override
  $PlaylistImageEntriesTable createAlias(String alias) {
    return $PlaylistImageEntriesTable(attachedDatabase, alias);
  }
}

class PlaylistImageRow extends DataClass
    implements Insertable<PlaylistImageRow> {
  final String playlistId;

  /// PNG ou JPEG, sans métadonnées.
  final Uint8List image;
  const PlaylistImageRow({required this.playlistId, required this.image});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['playlist_id'] = Variable<String>(playlistId);
    map['image'] = Variable<Uint8List>(image);
    return map;
  }

  PlaylistImageEntriesCompanion toCompanion(bool nullToAbsent) {
    return PlaylistImageEntriesCompanion(
      playlistId: Value(playlistId),
      image: Value(image),
    );
  }

  factory PlaylistImageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistImageRow(
      playlistId: serializer.fromJson<String>(json['playlistId']),
      image: serializer.fromJson<Uint8List>(json['image']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playlistId': serializer.toJson<String>(playlistId),
      'image': serializer.toJson<Uint8List>(image),
    };
  }

  PlaylistImageRow copyWith({String? playlistId, Uint8List? image}) =>
      PlaylistImageRow(
        playlistId: playlistId ?? this.playlistId,
        image: image ?? this.image,
      );
  PlaylistImageRow copyWithCompanion(PlaylistImageEntriesCompanion data) {
    return PlaylistImageRow(
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      image: data.image.present ? data.image.value : this.image,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistImageRow(')
          ..write('playlistId: $playlistId, ')
          ..write('image: $image')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(playlistId, $driftBlobEquality.hash(image));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistImageRow &&
          other.playlistId == this.playlistId &&
          $driftBlobEquality.equals(other.image, this.image));
}

class PlaylistImageEntriesCompanion extends UpdateCompanion<PlaylistImageRow> {
  final Value<String> playlistId;
  final Value<Uint8List> image;
  final Value<int> rowid;
  const PlaylistImageEntriesCompanion({
    this.playlistId = const Value.absent(),
    this.image = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistImageEntriesCompanion.insert({
    required String playlistId,
    required Uint8List image,
    this.rowid = const Value.absent(),
  }) : playlistId = Value(playlistId),
       image = Value(image);
  static Insertable<PlaylistImageRow> custom({
    Expression<String>? playlistId,
    Expression<Uint8List>? image,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (playlistId != null) 'playlist_id': playlistId,
      if (image != null) 'image': image,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistImageEntriesCompanion copyWith({
    Value<String>? playlistId,
    Value<Uint8List>? image,
    Value<int>? rowid,
  }) {
    return PlaylistImageEntriesCompanion(
      playlistId: playlistId ?? this.playlistId,
      image: image ?? this.image,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (image.present) {
      map['image'] = Variable<Uint8List>(image.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistImageEntriesCompanion(')
          ..write('playlistId: $playlistId, ')
          ..write('image: $image, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedItemEntriesTable extends SavedItemEntries
    with TableInfo<$SavedItemEntriesTable, SavedItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedItemEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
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
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artworkMeta = const VerificationMeta(
    'artwork',
  );
  @override
  late final GeneratedColumn<String> artwork = GeneratedColumn<String>(
    'artwork',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    itemId,
    title,
    subtitle,
    artwork,
    savedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedItemRow> instance, {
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
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    }
    if (data.containsKey('artwork')) {
      context.handle(
        _artworkMeta,
        artwork.isAcceptableOrUnknown(data['artwork']!, _artworkMeta),
      );
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind, itemId};
  @override
  SavedItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedItemRow(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      ),
      artwork: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork'],
      ),
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $SavedItemEntriesTable createAlias(String alias) {
    return $SavedItemEntriesTable(attachedDatabase, alias);
  }
}

class SavedItemRow extends DataClass implements Insertable<SavedItemRow> {
  /// `album` ou `artist`.
  final String kind;
  final String itemId;
  final String title;
  final String? subtitle;
  final String? artwork;
  final DateTime savedAt;
  const SavedItemRow({
    required this.kind,
    required this.itemId,
    required this.title,
    this.subtitle,
    this.artwork,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['item_id'] = Variable<String>(itemId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || subtitle != null) {
      map['subtitle'] = Variable<String>(subtitle);
    }
    if (!nullToAbsent || artwork != null) {
      map['artwork'] = Variable<String>(artwork);
    }
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  SavedItemEntriesCompanion toCompanion(bool nullToAbsent) {
    return SavedItemEntriesCompanion(
      kind: Value(kind),
      itemId: Value(itemId),
      title: Value(title),
      subtitle: subtitle == null && nullToAbsent
          ? const Value.absent()
          : Value(subtitle),
      artwork: artwork == null && nullToAbsent
          ? const Value.absent()
          : Value(artwork),
      savedAt: Value(savedAt),
    );
  }

  factory SavedItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedItemRow(
      kind: serializer.fromJson<String>(json['kind']),
      itemId: serializer.fromJson<String>(json['itemId']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String?>(json['subtitle']),
      artwork: serializer.fromJson<String?>(json['artwork']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'itemId': serializer.toJson<String>(itemId),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String?>(subtitle),
      'artwork': serializer.toJson<String?>(artwork),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  SavedItemRow copyWith({
    String? kind,
    String? itemId,
    String? title,
    Value<String?> subtitle = const Value.absent(),
    Value<String?> artwork = const Value.absent(),
    DateTime? savedAt,
  }) => SavedItemRow(
    kind: kind ?? this.kind,
    itemId: itemId ?? this.itemId,
    title: title ?? this.title,
    subtitle: subtitle.present ? subtitle.value : this.subtitle,
    artwork: artwork.present ? artwork.value : this.artwork,
    savedAt: savedAt ?? this.savedAt,
  );
  SavedItemRow copyWithCompanion(SavedItemEntriesCompanion data) {
    return SavedItemRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      artwork: data.artwork.present ? data.artwork.value : this.artwork,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedItemRow(')
          ..write('kind: $kind, ')
          ..write('itemId: $itemId, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('artwork: $artwork, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(kind, itemId, title, subtitle, artwork, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedItemRow &&
          other.kind == this.kind &&
          other.itemId == this.itemId &&
          other.title == this.title &&
          other.subtitle == this.subtitle &&
          other.artwork == this.artwork &&
          other.savedAt == this.savedAt);
}

class SavedItemEntriesCompanion extends UpdateCompanion<SavedItemRow> {
  final Value<String> kind;
  final Value<String> itemId;
  final Value<String> title;
  final Value<String?> subtitle;
  final Value<String?> artwork;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const SavedItemEntriesCompanion({
    this.kind = const Value.absent(),
    this.itemId = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.artwork = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedItemEntriesCompanion.insert({
    required String kind,
    required String itemId,
    required String title,
    this.subtitle = const Value.absent(),
    this.artwork = const Value.absent(),
    required DateTime savedAt,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       itemId = Value(itemId),
       title = Value(title),
       savedAt = Value(savedAt);
  static Insertable<SavedItemRow> custom({
    Expression<String>? kind,
    Expression<String>? itemId,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? artwork,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (itemId != null) 'item_id': itemId,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (artwork != null) 'artwork': artwork,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedItemEntriesCompanion copyWith({
    Value<String>? kind,
    Value<String>? itemId,
    Value<String>? title,
    Value<String?>? subtitle,
    Value<String?>? artwork,
    Value<DateTime>? savedAt,
    Value<int>? rowid,
  }) {
    return SavedItemEntriesCompanion(
      kind: kind ?? this.kind,
      itemId: itemId ?? this.itemId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      artwork: artwork ?? this.artwork,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (artwork.present) {
      map['artwork'] = Variable<String>(artwork.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedItemEntriesCompanion(')
          ..write('kind: $kind, ')
          ..write('itemId: $itemId, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('artwork: $artwork, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadEntriesTable extends DownloadEntries
    with TableInfo<$DownloadEntriesTable, DownloadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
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
  static const VerificationMeta _artistsMeta = const VerificationMeta(
    'artists',
  );
  @override
  late final GeneratedColumn<String> artists = GeneratedColumn<String>(
    'artists',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  @override
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artworkMeta = const VerificationMeta(
    'artwork',
  );
  @override
  late final GeneratedColumn<String> artwork = GeneratedColumn<String>(
    'artwork',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestedAtMeta = const VerificationMeta(
    'requestedAt',
  );
  @override
  late final GeneratedColumn<String> requestedAt = GeneratedColumn<String>(
    'requested_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _playedAtMeta = const VerificationMeta(
    'playedAt',
  );
  @override
  late final GeneratedColumn<String> playedAt = GeneratedColumn<String>(
    'played_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    videoId,
    title,
    artists,
    album,
    durationSeconds,
    artwork,
    status,
    requestedAt,
    playedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'downloads';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artists')) {
      context.handle(
        _artistsMeta,
        artists.isAcceptableOrUnknown(data['artists']!, _artistsMeta),
      );
    } else if (isInserting) {
      context.missing(_artistsMeta);
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('artwork')) {
      context.handle(
        _artworkMeta,
        artwork.isAcceptableOrUnknown(data['artwork']!, _artworkMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('requested_at')) {
      context.handle(
        _requestedAtMeta,
        requestedAt.isAcceptableOrUnknown(
          data['requested_at']!,
          _requestedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requestedAtMeta);
    }
    if (data.containsKey('played_at')) {
      context.handle(
        _playedAtMeta,
        playedAt.isAcceptableOrUnknown(data['played_at']!, _playedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {videoId};
  @override
  DownloadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadRow(
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artists: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artists'],
      )!,
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      artwork: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artwork'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      requestedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}requested_at'],
      )!,
      playedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}played_at'],
      ),
    );
  }

  @override
  $DownloadEntriesTable createAlias(String alias) {
    return $DownloadEntriesTable(attachedDatabase, alias);
  }
}

class DownloadRow extends DataClass implements Insertable<DownloadRow> {
  final String videoId;
  final String title;

  /// Artistes crédités, en JSON : `[{"name": …, "pageId": …}]`.
  final String artists;

  /// Album, en JSON comme un artiste.
  final String? album;
  final int? durationSeconds;
  final String? artwork;

  /// `waiting`, `done` ou `failed`.
  final String status;

  /// Demande de téléchargement, ISO 8601 en UTC.
  final String requestedAt;

  /// Dernière lecture depuis l'appareil, ISO 8601 en UTC.
  final String? playedAt;
  const DownloadRow({
    required this.videoId,
    required this.title,
    required this.artists,
    this.album,
    this.durationSeconds,
    this.artwork,
    required this.status,
    required this.requestedAt,
    this.playedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['video_id'] = Variable<String>(videoId);
    map['title'] = Variable<String>(title);
    map['artists'] = Variable<String>(artists);
    if (!nullToAbsent || album != null) {
      map['album'] = Variable<String>(album);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || artwork != null) {
      map['artwork'] = Variable<String>(artwork);
    }
    map['status'] = Variable<String>(status);
    map['requested_at'] = Variable<String>(requestedAt);
    if (!nullToAbsent || playedAt != null) {
      map['played_at'] = Variable<String>(playedAt);
    }
    return map;
  }

  DownloadEntriesCompanion toCompanion(bool nullToAbsent) {
    return DownloadEntriesCompanion(
      videoId: Value(videoId),
      title: Value(title),
      artists: Value(artists),
      album: album == null && nullToAbsent
          ? const Value.absent()
          : Value(album),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      artwork: artwork == null && nullToAbsent
          ? const Value.absent()
          : Value(artwork),
      status: Value(status),
      requestedAt: Value(requestedAt),
      playedAt: playedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(playedAt),
    );
  }

  factory DownloadRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadRow(
      videoId: serializer.fromJson<String>(json['videoId']),
      title: serializer.fromJson<String>(json['title']),
      artists: serializer.fromJson<String>(json['artists']),
      album: serializer.fromJson<String?>(json['album']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      artwork: serializer.fromJson<String?>(json['artwork']),
      status: serializer.fromJson<String>(json['status']),
      requestedAt: serializer.fromJson<String>(json['requestedAt']),
      playedAt: serializer.fromJson<String?>(json['playedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'videoId': serializer.toJson<String>(videoId),
      'title': serializer.toJson<String>(title),
      'artists': serializer.toJson<String>(artists),
      'album': serializer.toJson<String?>(album),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'artwork': serializer.toJson<String?>(artwork),
      'status': serializer.toJson<String>(status),
      'requestedAt': serializer.toJson<String>(requestedAt),
      'playedAt': serializer.toJson<String?>(playedAt),
    };
  }

  DownloadRow copyWith({
    String? videoId,
    String? title,
    String? artists,
    Value<String?> album = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<String?> artwork = const Value.absent(),
    String? status,
    String? requestedAt,
    Value<String?> playedAt = const Value.absent(),
  }) => DownloadRow(
    videoId: videoId ?? this.videoId,
    title: title ?? this.title,
    artists: artists ?? this.artists,
    album: album.present ? album.value : this.album,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    artwork: artwork.present ? artwork.value : this.artwork,
    status: status ?? this.status,
    requestedAt: requestedAt ?? this.requestedAt,
    playedAt: playedAt.present ? playedAt.value : this.playedAt,
  );
  DownloadRow copyWithCompanion(DownloadEntriesCompanion data) {
    return DownloadRow(
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      title: data.title.present ? data.title.value : this.title,
      artists: data.artists.present ? data.artists.value : this.artists,
      album: data.album.present ? data.album.value : this.album,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      artwork: data.artwork.present ? data.artwork.value : this.artwork,
      status: data.status.present ? data.status.value : this.status,
      requestedAt: data.requestedAt.present
          ? data.requestedAt.value
          : this.requestedAt,
      playedAt: data.playedAt.present ? data.playedAt.value : this.playedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadRow(')
          ..write('videoId: $videoId, ')
          ..write('title: $title, ')
          ..write('artists: $artists, ')
          ..write('album: $album, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('artwork: $artwork, ')
          ..write('status: $status, ')
          ..write('requestedAt: $requestedAt, ')
          ..write('playedAt: $playedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    videoId,
    title,
    artists,
    album,
    durationSeconds,
    artwork,
    status,
    requestedAt,
    playedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadRow &&
          other.videoId == this.videoId &&
          other.title == this.title &&
          other.artists == this.artists &&
          other.album == this.album &&
          other.durationSeconds == this.durationSeconds &&
          other.artwork == this.artwork &&
          other.status == this.status &&
          other.requestedAt == this.requestedAt &&
          other.playedAt == this.playedAt);
}

class DownloadEntriesCompanion extends UpdateCompanion<DownloadRow> {
  final Value<String> videoId;
  final Value<String> title;
  final Value<String> artists;
  final Value<String?> album;
  final Value<int?> durationSeconds;
  final Value<String?> artwork;
  final Value<String> status;
  final Value<String> requestedAt;
  final Value<String?> playedAt;
  final Value<int> rowid;
  const DownloadEntriesCompanion({
    this.videoId = const Value.absent(),
    this.title = const Value.absent(),
    this.artists = const Value.absent(),
    this.album = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.artwork = const Value.absent(),
    this.status = const Value.absent(),
    this.requestedAt = const Value.absent(),
    this.playedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadEntriesCompanion.insert({
    required String videoId,
    required String title,
    required String artists,
    this.album = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.artwork = const Value.absent(),
    required String status,
    required String requestedAt,
    this.playedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : videoId = Value(videoId),
       title = Value(title),
       artists = Value(artists),
       status = Value(status),
       requestedAt = Value(requestedAt);
  static Insertable<DownloadRow> custom({
    Expression<String>? videoId,
    Expression<String>? title,
    Expression<String>? artists,
    Expression<String>? album,
    Expression<int>? durationSeconds,
    Expression<String>? artwork,
    Expression<String>? status,
    Expression<String>? requestedAt,
    Expression<String>? playedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (videoId != null) 'video_id': videoId,
      if (title != null) 'title': title,
      if (artists != null) 'artists': artists,
      if (album != null) 'album': album,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (artwork != null) 'artwork': artwork,
      if (status != null) 'status': status,
      if (requestedAt != null) 'requested_at': requestedAt,
      if (playedAt != null) 'played_at': playedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadEntriesCompanion copyWith({
    Value<String>? videoId,
    Value<String>? title,
    Value<String>? artists,
    Value<String?>? album,
    Value<int?>? durationSeconds,
    Value<String?>? artwork,
    Value<String>? status,
    Value<String>? requestedAt,
    Value<String?>? playedAt,
    Value<int>? rowid,
  }) {
    return DownloadEntriesCompanion(
      videoId: videoId ?? this.videoId,
      title: title ?? this.title,
      artists: artists ?? this.artists,
      album: album ?? this.album,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      artwork: artwork ?? this.artwork,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      playedAt: playedAt ?? this.playedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artists.present) {
      map['artists'] = Variable<String>(artists.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (artwork.present) {
      map['artwork'] = Variable<String>(artwork.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (requestedAt.present) {
      map['requested_at'] = Variable<String>(requestedAt.value);
    }
    if (playedAt.present) {
      map['played_at'] = Variable<String>(playedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadEntriesCompanion(')
          ..write('videoId: $videoId, ')
          ..write('title: $title, ')
          ..write('artists: $artists, ')
          ..write('album: $album, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('artwork: $artwork, ')
          ..write('status: $status, ')
          ..write('requestedAt: $requestedAt, ')
          ..write('playedAt: $playedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadArtworkEntriesTable extends DownloadArtworkEntries
    with TableInfo<$DownloadArtworkEntriesTable, DownloadArtworkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadArtworkEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uriMeta = const VerificationMeta('uri');
  @override
  late final GeneratedColumn<String> uri = GeneratedColumn<String>(
    'uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<Uint8List> image = GeneratedColumn<Uint8List>(
    'image',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [uri, image];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_artworks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadArtworkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uri')) {
      context.handle(
        _uriMeta,
        uri.isAcceptableOrUnknown(data['uri']!, _uriMeta),
      );
    } else if (isInserting) {
      context.missing(_uriMeta);
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    } else if (isInserting) {
      context.missing(_imageMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uri};
  @override
  DownloadArtworkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadArtworkRow(
      uri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uri'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}image'],
      )!,
    );
  }

  @override
  $DownloadArtworkEntriesTable createAlias(String alias) {
    return $DownloadArtworkEntriesTable(attachedDatabase, alias);
  }
}

class DownloadArtworkRow extends DataClass
    implements Insertable<DownloadArtworkRow> {
  final String uri;
  final Uint8List image;
  const DownloadArtworkRow({required this.uri, required this.image});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uri'] = Variable<String>(uri);
    map['image'] = Variable<Uint8List>(image);
    return map;
  }

  DownloadArtworkEntriesCompanion toCompanion(bool nullToAbsent) {
    return DownloadArtworkEntriesCompanion(
      uri: Value(uri),
      image: Value(image),
    );
  }

  factory DownloadArtworkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadArtworkRow(
      uri: serializer.fromJson<String>(json['uri']),
      image: serializer.fromJson<Uint8List>(json['image']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uri': serializer.toJson<String>(uri),
      'image': serializer.toJson<Uint8List>(image),
    };
  }

  DownloadArtworkRow copyWith({String? uri, Uint8List? image}) =>
      DownloadArtworkRow(uri: uri ?? this.uri, image: image ?? this.image);
  DownloadArtworkRow copyWithCompanion(DownloadArtworkEntriesCompanion data) {
    return DownloadArtworkRow(
      uri: data.uri.present ? data.uri.value : this.uri,
      image: data.image.present ? data.image.value : this.image,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadArtworkRow(')
          ..write('uri: $uri, ')
          ..write('image: $image')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(uri, $driftBlobEquality.hash(image));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadArtworkRow &&
          other.uri == this.uri &&
          $driftBlobEquality.equals(other.image, this.image));
}

class DownloadArtworkEntriesCompanion
    extends UpdateCompanion<DownloadArtworkRow> {
  final Value<String> uri;
  final Value<Uint8List> image;
  final Value<int> rowid;
  const DownloadArtworkEntriesCompanion({
    this.uri = const Value.absent(),
    this.image = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadArtworkEntriesCompanion.insert({
    required String uri,
    required Uint8List image,
    this.rowid = const Value.absent(),
  }) : uri = Value(uri),
       image = Value(image);
  static Insertable<DownloadArtworkRow> custom({
    Expression<String>? uri,
    Expression<Uint8List>? image,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uri != null) 'uri': uri,
      if (image != null) 'image': image,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadArtworkEntriesCompanion copyWith({
    Value<String>? uri,
    Value<Uint8List>? image,
    Value<int>? rowid,
  }) {
    return DownloadArtworkEntriesCompanion(
      uri: uri ?? this.uri,
      image: image ?? this.image,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uri.present) {
      map['uri'] = Variable<String>(uri.value);
    }
    if (image.present) {
      map['image'] = Variable<Uint8List>(image.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadArtworkEntriesCompanion(')
          ..write('uri: $uri, ')
          ..write('image: $image, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadLyricsEntriesTable extends DownloadLyricsEntries
    with TableInfo<$DownloadLyricsEntriesTable, DownloadLyricsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadLyricsEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lyricsMeta = const VerificationMeta('lyrics');
  @override
  late final GeneratedColumn<String> lyrics = GeneratedColumn<String>(
    'lyrics',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _askedAtMeta = const VerificationMeta(
    'askedAt',
  );
  @override
  late final GeneratedColumn<String> askedAt = GeneratedColumn<String>(
    'asked_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [videoId, lyrics, askedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_lyrics';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadLyricsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('lyrics')) {
      context.handle(
        _lyricsMeta,
        lyrics.isAcceptableOrUnknown(data['lyrics']!, _lyricsMeta),
      );
    }
    if (data.containsKey('asked_at')) {
      context.handle(
        _askedAtMeta,
        askedAt.isAcceptableOrUnknown(data['asked_at']!, _askedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_askedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {videoId};
  @override
  DownloadLyricsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadLyricsRow(
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      lyrics: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lyrics'],
      ),
      askedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asked_at'],
      )!,
    );
  }

  @override
  $DownloadLyricsEntriesTable createAlias(String alias) {
    return $DownloadLyricsEntriesTable(attachedDatabase, alias);
  }
}

class DownloadLyricsRow extends DataClass
    implements Insertable<DownloadLyricsRow> {
  final String videoId;

  /// Paroles, en JSON comme dans le contrat d'API ; `null` : le titre n'en a
  /// pas.
  final String? lyrics;

  /// Demande au serveur, ISO 8601 en UTC.
  final String askedAt;
  const DownloadLyricsRow({
    required this.videoId,
    this.lyrics,
    required this.askedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['video_id'] = Variable<String>(videoId);
    if (!nullToAbsent || lyrics != null) {
      map['lyrics'] = Variable<String>(lyrics);
    }
    map['asked_at'] = Variable<String>(askedAt);
    return map;
  }

  DownloadLyricsEntriesCompanion toCompanion(bool nullToAbsent) {
    return DownloadLyricsEntriesCompanion(
      videoId: Value(videoId),
      lyrics: lyrics == null && nullToAbsent
          ? const Value.absent()
          : Value(lyrics),
      askedAt: Value(askedAt),
    );
  }

  factory DownloadLyricsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadLyricsRow(
      videoId: serializer.fromJson<String>(json['videoId']),
      lyrics: serializer.fromJson<String?>(json['lyrics']),
      askedAt: serializer.fromJson<String>(json['askedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'videoId': serializer.toJson<String>(videoId),
      'lyrics': serializer.toJson<String?>(lyrics),
      'askedAt': serializer.toJson<String>(askedAt),
    };
  }

  DownloadLyricsRow copyWith({
    String? videoId,
    Value<String?> lyrics = const Value.absent(),
    String? askedAt,
  }) => DownloadLyricsRow(
    videoId: videoId ?? this.videoId,
    lyrics: lyrics.present ? lyrics.value : this.lyrics,
    askedAt: askedAt ?? this.askedAt,
  );
  DownloadLyricsRow copyWithCompanion(DownloadLyricsEntriesCompanion data) {
    return DownloadLyricsRow(
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      lyrics: data.lyrics.present ? data.lyrics.value : this.lyrics,
      askedAt: data.askedAt.present ? data.askedAt.value : this.askedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadLyricsRow(')
          ..write('videoId: $videoId, ')
          ..write('lyrics: $lyrics, ')
          ..write('askedAt: $askedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(videoId, lyrics, askedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadLyricsRow &&
          other.videoId == this.videoId &&
          other.lyrics == this.lyrics &&
          other.askedAt == this.askedAt);
}

class DownloadLyricsEntriesCompanion
    extends UpdateCompanion<DownloadLyricsRow> {
  final Value<String> videoId;
  final Value<String?> lyrics;
  final Value<String> askedAt;
  final Value<int> rowid;
  const DownloadLyricsEntriesCompanion({
    this.videoId = const Value.absent(),
    this.lyrics = const Value.absent(),
    this.askedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadLyricsEntriesCompanion.insert({
    required String videoId,
    this.lyrics = const Value.absent(),
    required String askedAt,
    this.rowid = const Value.absent(),
  }) : videoId = Value(videoId),
       askedAt = Value(askedAt);
  static Insertable<DownloadLyricsRow> custom({
    Expression<String>? videoId,
    Expression<String>? lyrics,
    Expression<String>? askedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (videoId != null) 'video_id': videoId,
      if (lyrics != null) 'lyrics': lyrics,
      if (askedAt != null) 'asked_at': askedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadLyricsEntriesCompanion copyWith({
    Value<String>? videoId,
    Value<String?>? lyrics,
    Value<String>? askedAt,
    Value<int>? rowid,
  }) {
    return DownloadLyricsEntriesCompanion(
      videoId: videoId ?? this.videoId,
      lyrics: lyrics ?? this.lyrics,
      askedAt: askedAt ?? this.askedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (lyrics.present) {
      map['lyrics'] = Variable<String>(lyrics.value);
    }
    if (askedAt.present) {
      map['asked_at'] = Variable<String>(askedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadLyricsEntriesCompanion(')
          ..write('videoId: $videoId, ')
          ..write('lyrics: $lyrics, ')
          ..write('askedAt: $askedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListeningEventEntriesTable extends ListeningEventEntries
    with TableInfo<$ListeningEventEntriesTable, ListeningEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListeningEventEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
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
  static const VerificationMeta _artistsMeta = const VerificationMeta(
    'artists',
  );
  @override
  late final GeneratedColumn<String> artists = GeneratedColumn<String>(
    'artists',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtLocalMeta = const VerificationMeta(
    'startedAtLocal',
  );
  @override
  late final GeneratedColumn<String> startedAtLocal = GeneratedColumn<String>(
    'started_at_local',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinutesMeta = const VerificationMeta(
    'utcOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMinutes = GeneratedColumn<int>(
    'utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listenedMsMeta = const VerificationMeta(
    'listenedMs',
  );
  @override
  late final GeneratedColumn<int> listenedMs = GeneratedColumn<int>(
    'listened_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualifiedMeta = const VerificationMeta(
    'qualified',
  );
  @override
  late final GeneratedColumn<bool> qualified = GeneratedColumn<bool>(
    'qualified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("qualified" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventId,
    videoId,
    title,
    artists,
    startedAtLocal,
    utcOffsetMinutes,
    listenedMs,
    qualified,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'listening_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListeningEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artists')) {
      context.handle(
        _artistsMeta,
        artists.isAcceptableOrUnknown(data['artists']!, _artistsMeta),
      );
    } else if (isInserting) {
      context.missing(_artistsMeta);
    }
    if (data.containsKey('started_at_local')) {
      context.handle(
        _startedAtLocalMeta,
        startedAtLocal.isAcceptableOrUnknown(
          data['started_at_local']!,
          _startedAtLocalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtLocalMeta);
    }
    if (data.containsKey('utc_offset_minutes')) {
      context.handle(
        _utcOffsetMinutesMeta,
        utcOffsetMinutes.isAcceptableOrUnknown(
          data['utc_offset_minutes']!,
          _utcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinutesMeta);
    }
    if (data.containsKey('listened_ms')) {
      context.handle(
        _listenedMsMeta,
        listenedMs.isAcceptableOrUnknown(data['listened_ms']!, _listenedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_listenedMsMeta);
    }
    if (data.containsKey('qualified')) {
      context.handle(
        _qualifiedMeta,
        qualified.isAcceptableOrUnknown(data['qualified']!, _qualifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_qualifiedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId};
  @override
  ListeningEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListeningEventRow(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artists: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artists'],
      )!,
      startedAtLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at_local'],
      )!,
      utcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_minutes'],
      )!,
      listenedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}listened_ms'],
      )!,
      qualified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}qualified'],
      )!,
    );
  }

  @override
  $ListeningEventEntriesTable createAlias(String alias) {
    return $ListeningEventEntriesTable(attachedDatabase, alias);
  }
}

class ListeningEventRow extends DataClass
    implements Insertable<ListeningEventRow> {
  /// UUID version 4, aléatoire.
  final String eventId;
  final String videoId;
  final String title;

  /// Artistes crédités, en JSON : `[{"name": …, "pageId": …}]`.
  final String artists;

  /// Heure locale du début, ISO 8601 sans décalage : elle donne l'année
  /// civile de l'écoute, quel que soit le fuseau d'aujourd'hui.
  final String startedAtLocal;

  /// Décalage de cette heure locale avec UTC.
  final int utcOffsetMinutes;

  /// Temps réellement entendu, en millisecondes.
  final int listenedMs;

  /// Écoute qui compte (`QualifiedPlay`).
  final bool qualified;
  const ListeningEventRow({
    required this.eventId,
    required this.videoId,
    required this.title,
    required this.artists,
    required this.startedAtLocal,
    required this.utcOffsetMinutes,
    required this.listenedMs,
    required this.qualified,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['video_id'] = Variable<String>(videoId);
    map['title'] = Variable<String>(title);
    map['artists'] = Variable<String>(artists);
    map['started_at_local'] = Variable<String>(startedAtLocal);
    map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes);
    map['listened_ms'] = Variable<int>(listenedMs);
    map['qualified'] = Variable<bool>(qualified);
    return map;
  }

  ListeningEventEntriesCompanion toCompanion(bool nullToAbsent) {
    return ListeningEventEntriesCompanion(
      eventId: Value(eventId),
      videoId: Value(videoId),
      title: Value(title),
      artists: Value(artists),
      startedAtLocal: Value(startedAtLocal),
      utcOffsetMinutes: Value(utcOffsetMinutes),
      listenedMs: Value(listenedMs),
      qualified: Value(qualified),
    );
  }

  factory ListeningEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListeningEventRow(
      eventId: serializer.fromJson<String>(json['eventId']),
      videoId: serializer.fromJson<String>(json['videoId']),
      title: serializer.fromJson<String>(json['title']),
      artists: serializer.fromJson<String>(json['artists']),
      startedAtLocal: serializer.fromJson<String>(json['startedAtLocal']),
      utcOffsetMinutes: serializer.fromJson<int>(json['utcOffsetMinutes']),
      listenedMs: serializer.fromJson<int>(json['listenedMs']),
      qualified: serializer.fromJson<bool>(json['qualified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'videoId': serializer.toJson<String>(videoId),
      'title': serializer.toJson<String>(title),
      'artists': serializer.toJson<String>(artists),
      'startedAtLocal': serializer.toJson<String>(startedAtLocal),
      'utcOffsetMinutes': serializer.toJson<int>(utcOffsetMinutes),
      'listenedMs': serializer.toJson<int>(listenedMs),
      'qualified': serializer.toJson<bool>(qualified),
    };
  }

  ListeningEventRow copyWith({
    String? eventId,
    String? videoId,
    String? title,
    String? artists,
    String? startedAtLocal,
    int? utcOffsetMinutes,
    int? listenedMs,
    bool? qualified,
  }) => ListeningEventRow(
    eventId: eventId ?? this.eventId,
    videoId: videoId ?? this.videoId,
    title: title ?? this.title,
    artists: artists ?? this.artists,
    startedAtLocal: startedAtLocal ?? this.startedAtLocal,
    utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
    listenedMs: listenedMs ?? this.listenedMs,
    qualified: qualified ?? this.qualified,
  );
  ListeningEventRow copyWithCompanion(ListeningEventEntriesCompanion data) {
    return ListeningEventRow(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      title: data.title.present ? data.title.value : this.title,
      artists: data.artists.present ? data.artists.value : this.artists,
      startedAtLocal: data.startedAtLocal.present
          ? data.startedAtLocal.value
          : this.startedAtLocal,
      utcOffsetMinutes: data.utcOffsetMinutes.present
          ? data.utcOffsetMinutes.value
          : this.utcOffsetMinutes,
      listenedMs: data.listenedMs.present
          ? data.listenedMs.value
          : this.listenedMs,
      qualified: data.qualified.present ? data.qualified.value : this.qualified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListeningEventRow(')
          ..write('eventId: $eventId, ')
          ..write('videoId: $videoId, ')
          ..write('title: $title, ')
          ..write('artists: $artists, ')
          ..write('startedAtLocal: $startedAtLocal, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('listenedMs: $listenedMs, ')
          ..write('qualified: $qualified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventId,
    videoId,
    title,
    artists,
    startedAtLocal,
    utcOffsetMinutes,
    listenedMs,
    qualified,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListeningEventRow &&
          other.eventId == this.eventId &&
          other.videoId == this.videoId &&
          other.title == this.title &&
          other.artists == this.artists &&
          other.startedAtLocal == this.startedAtLocal &&
          other.utcOffsetMinutes == this.utcOffsetMinutes &&
          other.listenedMs == this.listenedMs &&
          other.qualified == this.qualified);
}

class ListeningEventEntriesCompanion
    extends UpdateCompanion<ListeningEventRow> {
  final Value<String> eventId;
  final Value<String> videoId;
  final Value<String> title;
  final Value<String> artists;
  final Value<String> startedAtLocal;
  final Value<int> utcOffsetMinutes;
  final Value<int> listenedMs;
  final Value<bool> qualified;
  final Value<int> rowid;
  const ListeningEventEntriesCompanion({
    this.eventId = const Value.absent(),
    this.videoId = const Value.absent(),
    this.title = const Value.absent(),
    this.artists = const Value.absent(),
    this.startedAtLocal = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.listenedMs = const Value.absent(),
    this.qualified = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListeningEventEntriesCompanion.insert({
    required String eventId,
    required String videoId,
    required String title,
    required String artists,
    required String startedAtLocal,
    required int utcOffsetMinutes,
    required int listenedMs,
    required bool qualified,
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       videoId = Value(videoId),
       title = Value(title),
       artists = Value(artists),
       startedAtLocal = Value(startedAtLocal),
       utcOffsetMinutes = Value(utcOffsetMinutes),
       listenedMs = Value(listenedMs),
       qualified = Value(qualified);
  static Insertable<ListeningEventRow> custom({
    Expression<String>? eventId,
    Expression<String>? videoId,
    Expression<String>? title,
    Expression<String>? artists,
    Expression<String>? startedAtLocal,
    Expression<int>? utcOffsetMinutes,
    Expression<int>? listenedMs,
    Expression<bool>? qualified,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (videoId != null) 'video_id': videoId,
      if (title != null) 'title': title,
      if (artists != null) 'artists': artists,
      if (startedAtLocal != null) 'started_at_local': startedAtLocal,
      if (utcOffsetMinutes != null) 'utc_offset_minutes': utcOffsetMinutes,
      if (listenedMs != null) 'listened_ms': listenedMs,
      if (qualified != null) 'qualified': qualified,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListeningEventEntriesCompanion copyWith({
    Value<String>? eventId,
    Value<String>? videoId,
    Value<String>? title,
    Value<String>? artists,
    Value<String>? startedAtLocal,
    Value<int>? utcOffsetMinutes,
    Value<int>? listenedMs,
    Value<bool>? qualified,
    Value<int>? rowid,
  }) {
    return ListeningEventEntriesCompanion(
      eventId: eventId ?? this.eventId,
      videoId: videoId ?? this.videoId,
      title: title ?? this.title,
      artists: artists ?? this.artists,
      startedAtLocal: startedAtLocal ?? this.startedAtLocal,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      listenedMs: listenedMs ?? this.listenedMs,
      qualified: qualified ?? this.qualified,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artists.present) {
      map['artists'] = Variable<String>(artists.value);
    }
    if (startedAtLocal.present) {
      map['started_at_local'] = Variable<String>(startedAtLocal.value);
    }
    if (utcOffsetMinutes.present) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes.value);
    }
    if (listenedMs.present) {
      map['listened_ms'] = Variable<int>(listenedMs.value);
    }
    if (qualified.present) {
      map['qualified'] = Variable<bool>(qualified.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListeningEventEntriesCompanion(')
          ..write('eventId: $eventId, ')
          ..write('videoId: $videoId, ')
          ..write('title: $title, ')
          ..write('artists: $artists, ')
          ..write('startedAtLocal: $startedAtLocal, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('listenedMs: $listenedMs, ')
          ..write('qualified: $qualified, ')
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
  late final $LibraryPlaylistEntriesTable libraryPlaylistEntries =
      $LibraryPlaylistEntriesTable(this);
  late final $LikedTrackEntriesTable likedTrackEntries =
      $LikedTrackEntriesTable(this);
  late final $KeptPlaylistEntriesTable keptPlaylistEntries =
      $KeptPlaylistEntriesTable(this);
  late final $PlaylistTrackEntriesTable playlistTrackEntries =
      $PlaylistTrackEntriesTable(this);
  late final $PendingChangeEntriesTable pendingChangeEntries =
      $PendingChangeEntriesTable(this);
  late final $PlaylistImageEntriesTable playlistImageEntries =
      $PlaylistImageEntriesTable(this);
  late final $SavedItemEntriesTable savedItemEntries = $SavedItemEntriesTable(
    this,
  );
  late final $DownloadEntriesTable downloadEntries = $DownloadEntriesTable(
    this,
  );
  late final $DownloadArtworkEntriesTable downloadArtworkEntries =
      $DownloadArtworkEntriesTable(this);
  late final $DownloadLyricsEntriesTable downloadLyricsEntries =
      $DownloadLyricsEntriesTable(this);
  late final $ListeningEventEntriesTable listeningEventEntries =
      $ListeningEventEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    spaceSettings,
    recentSearchEntries,
    keptSearchResultEntries,
    keptCatalogPageEntries,
    libraryPlaylistEntries,
    likedTrackEntries,
    keptPlaylistEntries,
    playlistTrackEntries,
    pendingChangeEntries,
    playlistImageEntries,
    savedItemEntries,
    downloadEntries,
    downloadArtworkEntries,
    downloadLyricsEntries,
    listeningEventEntries,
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
typedef $$LibraryPlaylistEntriesTableCreateCompanionBuilder =
    LibraryPlaylistEntriesCompanion Function({
      required String playlistId,
      required int position,
      required String title,
      required int trackCount,
      required String visibility,
      Value<String?> artwork,
      Value<int> rowid,
    });
typedef $$LibraryPlaylistEntriesTableUpdateCompanionBuilder =
    LibraryPlaylistEntriesCompanion Function({
      Value<String> playlistId,
      Value<int> position,
      Value<String> title,
      Value<int> trackCount,
      Value<String> visibility,
      Value<String?> artwork,
      Value<int> rowid,
    });

class $$LibraryPlaylistEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $LibraryPlaylistEntriesTable> {
  $$LibraryPlaylistEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackCount => $composableBuilder(
    column: $table.trackCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LibraryPlaylistEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $LibraryPlaylistEntriesTable> {
  $$LibraryPlaylistEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackCount => $composableBuilder(
    column: $table.trackCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibraryPlaylistEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $LibraryPlaylistEntriesTable> {
  $$LibraryPlaylistEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get trackCount => $composableBuilder(
    column: $table.trackCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<String> get artwork =>
      $composableBuilder(column: $table.artwork, builder: (column) => column);
}

class $$LibraryPlaylistEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $LibraryPlaylistEntriesTable,
          LibraryPlaylistRow,
          $$LibraryPlaylistEntriesTableFilterComposer,
          $$LibraryPlaylistEntriesTableOrderingComposer,
          $$LibraryPlaylistEntriesTableAnnotationComposer,
          $$LibraryPlaylistEntriesTableCreateCompanionBuilder,
          $$LibraryPlaylistEntriesTableUpdateCompanionBuilder,
          (
            LibraryPlaylistRow,
            BaseReferences<
              _$SpaceDatabase,
              $LibraryPlaylistEntriesTable,
              LibraryPlaylistRow
            >,
          ),
          LibraryPlaylistRow,
          PrefetchHooks Function()
        > {
  $$LibraryPlaylistEntriesTableTableManager(
    _$SpaceDatabase db,
    $LibraryPlaylistEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryPlaylistEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LibraryPlaylistEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LibraryPlaylistEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> playlistId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> trackCount = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<String?> artwork = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryPlaylistEntriesCompanion(
                playlistId: playlistId,
                position: position,
                title: title,
                trackCount: trackCount,
                visibility: visibility,
                artwork: artwork,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String playlistId,
                required int position,
                required String title,
                required int trackCount,
                required String visibility,
                Value<String?> artwork = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryPlaylistEntriesCompanion.insert(
                playlistId: playlistId,
                position: position,
                title: title,
                trackCount: trackCount,
                visibility: visibility,
                artwork: artwork,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibraryPlaylistEntriesTable, LibraryPlaylistRow>(
                    table,
                  ),
                  BaseReferences<
                    _$SpaceDatabase,
                    $LibraryPlaylistEntriesTable,
                    LibraryPlaylistRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LibraryPlaylistEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $LibraryPlaylistEntriesTable,
      LibraryPlaylistRow,
      $$LibraryPlaylistEntriesTableFilterComposer,
      $$LibraryPlaylistEntriesTableOrderingComposer,
      $$LibraryPlaylistEntriesTableAnnotationComposer,
      $$LibraryPlaylistEntriesTableCreateCompanionBuilder,
      $$LibraryPlaylistEntriesTableUpdateCompanionBuilder,
      (
        LibraryPlaylistRow,
        BaseReferences<
          _$SpaceDatabase,
          $LibraryPlaylistEntriesTable,
          LibraryPlaylistRow
        >,
      ),
      LibraryPlaylistRow,
      PrefetchHooks Function()
    >;
typedef $$LikedTrackEntriesTableCreateCompanionBuilder =
    LikedTrackEntriesCompanion Function({
      required String videoId,
      required int position,
      required String title,
      required String artists,
      Value<String?> album,
      Value<int?> durationSeconds,
      Value<String?> artwork,
      Value<int> rowid,
    });
typedef $$LikedTrackEntriesTableUpdateCompanionBuilder =
    LikedTrackEntriesCompanion Function({
      Value<String> videoId,
      Value<int> position,
      Value<String> title,
      Value<String> artists,
      Value<String?> album,
      Value<int?> durationSeconds,
      Value<String?> artwork,
      Value<int> rowid,
    });

class $$LikedTrackEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $LikedTrackEntriesTable> {
  $$LikedTrackEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artists => $composableBuilder(
    column: $table.artists,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LikedTrackEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $LikedTrackEntriesTable> {
  $$LikedTrackEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artists => $composableBuilder(
    column: $table.artists,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LikedTrackEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $LikedTrackEntriesTable> {
  $$LikedTrackEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get videoId =>
      $composableBuilder(column: $table.videoId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artists =>
      $composableBuilder(column: $table.artists, builder: (column) => column);

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get artwork =>
      $composableBuilder(column: $table.artwork, builder: (column) => column);
}

class $$LikedTrackEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $LikedTrackEntriesTable,
          LikedTrackRow,
          $$LikedTrackEntriesTableFilterComposer,
          $$LikedTrackEntriesTableOrderingComposer,
          $$LikedTrackEntriesTableAnnotationComposer,
          $$LikedTrackEntriesTableCreateCompanionBuilder,
          $$LikedTrackEntriesTableUpdateCompanionBuilder,
          (
            LikedTrackRow,
            BaseReferences<
              _$SpaceDatabase,
              $LikedTrackEntriesTable,
              LikedTrackRow
            >,
          ),
          LikedTrackRow,
          PrefetchHooks Function()
        > {
  $$LikedTrackEntriesTableTableManager(
    _$SpaceDatabase db,
    $LikedTrackEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LikedTrackEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LikedTrackEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LikedTrackEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> videoId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artists = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String?> artwork = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LikedTrackEntriesCompanion(
                videoId: videoId,
                position: position,
                title: title,
                artists: artists,
                album: album,
                durationSeconds: durationSeconds,
                artwork: artwork,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String videoId,
                required int position,
                required String title,
                required String artists,
                Value<String?> album = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String?> artwork = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LikedTrackEntriesCompanion.insert(
                videoId: videoId,
                position: position,
                title: title,
                artists: artists,
                album: album,
                durationSeconds: durationSeconds,
                artwork: artwork,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LikedTrackEntriesTable, LikedTrackRow>(table),
                  BaseReferences<
                    _$SpaceDatabase,
                    $LikedTrackEntriesTable,
                    LikedTrackRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LikedTrackEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $LikedTrackEntriesTable,
      LikedTrackRow,
      $$LikedTrackEntriesTableFilterComposer,
      $$LikedTrackEntriesTableOrderingComposer,
      $$LikedTrackEntriesTableAnnotationComposer,
      $$LikedTrackEntriesTableCreateCompanionBuilder,
      $$LikedTrackEntriesTableUpdateCompanionBuilder,
      (
        LikedTrackRow,
        BaseReferences<_$SpaceDatabase, $LikedTrackEntriesTable, LikedTrackRow>,
      ),
      LikedTrackRow,
      PrefetchHooks Function()
    >;
typedef $$KeptPlaylistEntriesTableCreateCompanionBuilder =
    KeptPlaylistEntriesCompanion Function({
      required String playlistId,
      required String title,
      required int trackCount,
      required String visibility,
      Value<String?> artwork,
      Value<String?> description,
      required String syncedAt,
      Value<int> rowid,
    });
typedef $$KeptPlaylistEntriesTableUpdateCompanionBuilder =
    KeptPlaylistEntriesCompanion Function({
      Value<String> playlistId,
      Value<String> title,
      Value<int> trackCount,
      Value<String> visibility,
      Value<String?> artwork,
      Value<String?> description,
      Value<String> syncedAt,
      Value<int> rowid,
    });

class $$KeptPlaylistEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $KeptPlaylistEntriesTable> {
  $$KeptPlaylistEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackCount => $composableBuilder(
    column: $table.trackCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KeptPlaylistEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $KeptPlaylistEntriesTable> {
  $$KeptPlaylistEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackCount => $composableBuilder(
    column: $table.trackCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KeptPlaylistEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $KeptPlaylistEntriesTable> {
  $$KeptPlaylistEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get trackCount => $composableBuilder(
    column: $table.trackCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => column,
  );

  GeneratedColumn<String> get artwork =>
      $composableBuilder(column: $table.artwork, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$KeptPlaylistEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $KeptPlaylistEntriesTable,
          KeptPlaylistRow,
          $$KeptPlaylistEntriesTableFilterComposer,
          $$KeptPlaylistEntriesTableOrderingComposer,
          $$KeptPlaylistEntriesTableAnnotationComposer,
          $$KeptPlaylistEntriesTableCreateCompanionBuilder,
          $$KeptPlaylistEntriesTableUpdateCompanionBuilder,
          (
            KeptPlaylistRow,
            BaseReferences<
              _$SpaceDatabase,
              $KeptPlaylistEntriesTable,
              KeptPlaylistRow
            >,
          ),
          KeptPlaylistRow,
          PrefetchHooks Function()
        > {
  $$KeptPlaylistEntriesTableTableManager(
    _$SpaceDatabase db,
    $KeptPlaylistEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeptPlaylistEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KeptPlaylistEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$KeptPlaylistEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> playlistId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> trackCount = const Value.absent(),
                Value<String> visibility = const Value.absent(),
                Value<String?> artwork = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KeptPlaylistEntriesCompanion(
                playlistId: playlistId,
                title: title,
                trackCount: trackCount,
                visibility: visibility,
                artwork: artwork,
                description: description,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String playlistId,
                required String title,
                required int trackCount,
                required String visibility,
                Value<String?> artwork = const Value.absent(),
                Value<String?> description = const Value.absent(),
                required String syncedAt,
                Value<int> rowid = const Value.absent(),
              }) => KeptPlaylistEntriesCompanion.insert(
                playlistId: playlistId,
                title: title,
                trackCount: trackCount,
                visibility: visibility,
                artwork: artwork,
                description: description,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeptPlaylistEntriesTable, KeptPlaylistRow>(
                    table,
                  ),
                  BaseReferences<
                    _$SpaceDatabase,
                    $KeptPlaylistEntriesTable,
                    KeptPlaylistRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KeptPlaylistEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $KeptPlaylistEntriesTable,
      KeptPlaylistRow,
      $$KeptPlaylistEntriesTableFilterComposer,
      $$KeptPlaylistEntriesTableOrderingComposer,
      $$KeptPlaylistEntriesTableAnnotationComposer,
      $$KeptPlaylistEntriesTableCreateCompanionBuilder,
      $$KeptPlaylistEntriesTableUpdateCompanionBuilder,
      (
        KeptPlaylistRow,
        BaseReferences<
          _$SpaceDatabase,
          $KeptPlaylistEntriesTable,
          KeptPlaylistRow
        >,
      ),
      KeptPlaylistRow,
      PrefetchHooks Function()
    >;
typedef $$PlaylistTrackEntriesTableCreateCompanionBuilder =
    PlaylistTrackEntriesCompanion Function({
      required String playlistId,
      required int position,
      required String videoId,
      required String title,
      required String artists,
      Value<String?> album,
      Value<int?> durationSeconds,
      Value<String?> artwork,
      Value<String?> itemId,
      Value<int> rowid,
    });
typedef $$PlaylistTrackEntriesTableUpdateCompanionBuilder =
    PlaylistTrackEntriesCompanion Function({
      Value<String> playlistId,
      Value<int> position,
      Value<String> videoId,
      Value<String> title,
      Value<String> artists,
      Value<String?> album,
      Value<int?> durationSeconds,
      Value<String?> artwork,
      Value<String?> itemId,
      Value<int> rowid,
    });

class $$PlaylistTrackEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $PlaylistTrackEntriesTable> {
  $$PlaylistTrackEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artists => $composableBuilder(
    column: $table.artists,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlaylistTrackEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $PlaylistTrackEntriesTable> {
  $$PlaylistTrackEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artists => $composableBuilder(
    column: $table.artists,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaylistTrackEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $PlaylistTrackEntriesTable> {
  $$PlaylistTrackEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get videoId =>
      $composableBuilder(column: $table.videoId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artists =>
      $composableBuilder(column: $table.artists, builder: (column) => column);

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get artwork =>
      $composableBuilder(column: $table.artwork, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);
}

class $$PlaylistTrackEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $PlaylistTrackEntriesTable,
          PlaylistTrackRow,
          $$PlaylistTrackEntriesTableFilterComposer,
          $$PlaylistTrackEntriesTableOrderingComposer,
          $$PlaylistTrackEntriesTableAnnotationComposer,
          $$PlaylistTrackEntriesTableCreateCompanionBuilder,
          $$PlaylistTrackEntriesTableUpdateCompanionBuilder,
          (
            PlaylistTrackRow,
            BaseReferences<
              _$SpaceDatabase,
              $PlaylistTrackEntriesTable,
              PlaylistTrackRow
            >,
          ),
          PlaylistTrackRow,
          PrefetchHooks Function()
        > {
  $$PlaylistTrackEntriesTableTableManager(
    _$SpaceDatabase db,
    $PlaylistTrackEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistTrackEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistTrackEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlaylistTrackEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> playlistId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> videoId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artists = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String?> artwork = const Value.absent(),
                Value<String?> itemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistTrackEntriesCompanion(
                playlistId: playlistId,
                position: position,
                videoId: videoId,
                title: title,
                artists: artists,
                album: album,
                durationSeconds: durationSeconds,
                artwork: artwork,
                itemId: itemId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String playlistId,
                required int position,
                required String videoId,
                required String title,
                required String artists,
                Value<String?> album = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String?> artwork = const Value.absent(),
                Value<String?> itemId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistTrackEntriesCompanion.insert(
                playlistId: playlistId,
                position: position,
                videoId: videoId,
                title: title,
                artists: artists,
                album: album,
                durationSeconds: durationSeconds,
                artwork: artwork,
                itemId: itemId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistTrackEntriesTable, PlaylistTrackRow>(
                    table,
                  ),
                  BaseReferences<
                    _$SpaceDatabase,
                    $PlaylistTrackEntriesTable,
                    PlaylistTrackRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaylistTrackEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $PlaylistTrackEntriesTable,
      PlaylistTrackRow,
      $$PlaylistTrackEntriesTableFilterComposer,
      $$PlaylistTrackEntriesTableOrderingComposer,
      $$PlaylistTrackEntriesTableAnnotationComposer,
      $$PlaylistTrackEntriesTableCreateCompanionBuilder,
      $$PlaylistTrackEntriesTableUpdateCompanionBuilder,
      (
        PlaylistTrackRow,
        BaseReferences<
          _$SpaceDatabase,
          $PlaylistTrackEntriesTable,
          PlaylistTrackRow
        >,
      ),
      PlaylistTrackRow,
      PrefetchHooks Function()
    >;
typedef $$PendingChangeEntriesTableCreateCompanionBuilder =
    PendingChangeEntriesCompanion Function({
      required String id,
      required String operation,
      required String target,
      required String payload,
      required String createdAt,
      required int attempts,
      Value<String?> nextAttemptAt,
      required bool failed,
      Value<int> rowid,
    });
typedef $$PendingChangeEntriesTableUpdateCompanionBuilder =
    PendingChangeEntriesCompanion Function({
      Value<String> id,
      Value<String> operation,
      Value<String> target,
      Value<String> payload,
      Value<String> createdAt,
      Value<int> attempts,
      Value<String?> nextAttemptAt,
      Value<bool> failed,
      Value<int> rowid,
    });

class $$PendingChangeEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $PendingChangeEntriesTable> {
  $$PendingChangeEntriesTableFilterComposer({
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

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingChangeEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $PendingChangeEntriesTable> {
  $$PendingChangeEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingChangeEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $PendingChangeEntriesTable> {
  $$PendingChangeEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get failed =>
      $composableBuilder(column: $table.failed, builder: (column) => column);
}

class $$PendingChangeEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $PendingChangeEntriesTable,
          PendingChangeRow,
          $$PendingChangeEntriesTableFilterComposer,
          $$PendingChangeEntriesTableOrderingComposer,
          $$PendingChangeEntriesTableAnnotationComposer,
          $$PendingChangeEntriesTableCreateCompanionBuilder,
          $$PendingChangeEntriesTableUpdateCompanionBuilder,
          (
            PendingChangeRow,
            BaseReferences<
              _$SpaceDatabase,
              $PendingChangeEntriesTable,
              PendingChangeRow
            >,
          ),
          PendingChangeRow,
          PrefetchHooks Function()
        > {
  $$PendingChangeEntriesTableTableManager(
    _$SpaceDatabase db,
    $PendingChangeEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingChangeEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingChangeEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PendingChangeEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> nextAttemptAt = const Value.absent(),
                Value<bool> failed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingChangeEntriesCompanion(
                id: id,
                operation: operation,
                target: target,
                payload: payload,
                createdAt: createdAt,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                failed: failed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String operation,
                required String target,
                required String payload,
                required String createdAt,
                required int attempts,
                Value<String?> nextAttemptAt = const Value.absent(),
                required bool failed,
                Value<int> rowid = const Value.absent(),
              }) => PendingChangeEntriesCompanion.insert(
                id: id,
                operation: operation,
                target: target,
                payload: payload,
                createdAt: createdAt,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                failed: failed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingChangeEntriesTable, PendingChangeRow>(
                    table,
                  ),
                  BaseReferences<
                    _$SpaceDatabase,
                    $PendingChangeEntriesTable,
                    PendingChangeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingChangeEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $PendingChangeEntriesTable,
      PendingChangeRow,
      $$PendingChangeEntriesTableFilterComposer,
      $$PendingChangeEntriesTableOrderingComposer,
      $$PendingChangeEntriesTableAnnotationComposer,
      $$PendingChangeEntriesTableCreateCompanionBuilder,
      $$PendingChangeEntriesTableUpdateCompanionBuilder,
      (
        PendingChangeRow,
        BaseReferences<
          _$SpaceDatabase,
          $PendingChangeEntriesTable,
          PendingChangeRow
        >,
      ),
      PendingChangeRow,
      PrefetchHooks Function()
    >;
typedef $$PlaylistImageEntriesTableCreateCompanionBuilder =
    PlaylistImageEntriesCompanion Function({
      required String playlistId,
      required Uint8List image,
      Value<int> rowid,
    });
typedef $$PlaylistImageEntriesTableUpdateCompanionBuilder =
    PlaylistImageEntriesCompanion Function({
      Value<String> playlistId,
      Value<Uint8List> image,
      Value<int> rowid,
    });

class $$PlaylistImageEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $PlaylistImageEntriesTable> {
  $$PlaylistImageEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlaylistImageEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $PlaylistImageEntriesTable> {
  $$PlaylistImageEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaylistImageEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $PlaylistImageEntriesTable> {
  $$PlaylistImageEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);
}

class $$PlaylistImageEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $PlaylistImageEntriesTable,
          PlaylistImageRow,
          $$PlaylistImageEntriesTableFilterComposer,
          $$PlaylistImageEntriesTableOrderingComposer,
          $$PlaylistImageEntriesTableAnnotationComposer,
          $$PlaylistImageEntriesTableCreateCompanionBuilder,
          $$PlaylistImageEntriesTableUpdateCompanionBuilder,
          (
            PlaylistImageRow,
            BaseReferences<
              _$SpaceDatabase,
              $PlaylistImageEntriesTable,
              PlaylistImageRow
            >,
          ),
          PlaylistImageRow,
          PrefetchHooks Function()
        > {
  $$PlaylistImageEntriesTableTableManager(
    _$SpaceDatabase db,
    $PlaylistImageEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistImageEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistImageEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlaylistImageEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> playlistId = const Value.absent(),
                Value<Uint8List> image = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistImageEntriesCompanion(
                playlistId: playlistId,
                image: image,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String playlistId,
                required Uint8List image,
                Value<int> rowid = const Value.absent(),
              }) => PlaylistImageEntriesCompanion.insert(
                playlistId: playlistId,
                image: image,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistImageEntriesTable, PlaylistImageRow>(
                    table,
                  ),
                  BaseReferences<
                    _$SpaceDatabase,
                    $PlaylistImageEntriesTable,
                    PlaylistImageRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaylistImageEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $PlaylistImageEntriesTable,
      PlaylistImageRow,
      $$PlaylistImageEntriesTableFilterComposer,
      $$PlaylistImageEntriesTableOrderingComposer,
      $$PlaylistImageEntriesTableAnnotationComposer,
      $$PlaylistImageEntriesTableCreateCompanionBuilder,
      $$PlaylistImageEntriesTableUpdateCompanionBuilder,
      (
        PlaylistImageRow,
        BaseReferences<
          _$SpaceDatabase,
          $PlaylistImageEntriesTable,
          PlaylistImageRow
        >,
      ),
      PlaylistImageRow,
      PrefetchHooks Function()
    >;
typedef $$SavedItemEntriesTableCreateCompanionBuilder =
    SavedItemEntriesCompanion Function({
      required String kind,
      required String itemId,
      required String title,
      Value<String?> subtitle,
      Value<String?> artwork,
      required DateTime savedAt,
      Value<int> rowid,
    });
typedef $$SavedItemEntriesTableUpdateCompanionBuilder =
    SavedItemEntriesCompanion Function({
      Value<String> kind,
      Value<String> itemId,
      Value<String> title,
      Value<String?> subtitle,
      Value<String?> artwork,
      Value<DateTime> savedAt,
      Value<int> rowid,
    });

class $$SavedItemEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $SavedItemEntriesTable> {
  $$SavedItemEntriesTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedItemEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $SavedItemEntriesTable> {
  $$SavedItemEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedItemEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $SavedItemEntriesTable> {
  $$SavedItemEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get artwork =>
      $composableBuilder(column: $table.artwork, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$SavedItemEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $SavedItemEntriesTable,
          SavedItemRow,
          $$SavedItemEntriesTableFilterComposer,
          $$SavedItemEntriesTableOrderingComposer,
          $$SavedItemEntriesTableAnnotationComposer,
          $$SavedItemEntriesTableCreateCompanionBuilder,
          $$SavedItemEntriesTableUpdateCompanionBuilder,
          (
            SavedItemRow,
            BaseReferences<
              _$SpaceDatabase,
              $SavedItemEntriesTable,
              SavedItemRow
            >,
          ),
          SavedItemRow,
          PrefetchHooks Function()
        > {
  $$SavedItemEntriesTableTableManager(
    _$SpaceDatabase db,
    $SavedItemEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedItemEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedItemEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedItemEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> subtitle = const Value.absent(),
                Value<String?> artwork = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedItemEntriesCompanion(
                kind: kind,
                itemId: itemId,
                title: title,
                subtitle: subtitle,
                artwork: artwork,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String itemId,
                required String title,
                Value<String?> subtitle = const Value.absent(),
                Value<String?> artwork = const Value.absent(),
                required DateTime savedAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedItemEntriesCompanion.insert(
                kind: kind,
                itemId: itemId,
                title: title,
                subtitle: subtitle,
                artwork: artwork,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedItemEntriesTable, SavedItemRow>(table),
                  BaseReferences<
                    _$SpaceDatabase,
                    $SavedItemEntriesTable,
                    SavedItemRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedItemEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $SavedItemEntriesTable,
      SavedItemRow,
      $$SavedItemEntriesTableFilterComposer,
      $$SavedItemEntriesTableOrderingComposer,
      $$SavedItemEntriesTableAnnotationComposer,
      $$SavedItemEntriesTableCreateCompanionBuilder,
      $$SavedItemEntriesTableUpdateCompanionBuilder,
      (
        SavedItemRow,
        BaseReferences<_$SpaceDatabase, $SavedItemEntriesTable, SavedItemRow>,
      ),
      SavedItemRow,
      PrefetchHooks Function()
    >;
typedef $$DownloadEntriesTableCreateCompanionBuilder =
    DownloadEntriesCompanion Function({
      required String videoId,
      required String title,
      required String artists,
      Value<String?> album,
      Value<int?> durationSeconds,
      Value<String?> artwork,
      required String status,
      required String requestedAt,
      Value<String?> playedAt,
      Value<int> rowid,
    });
typedef $$DownloadEntriesTableUpdateCompanionBuilder =
    DownloadEntriesCompanion Function({
      Value<String> videoId,
      Value<String> title,
      Value<String> artists,
      Value<String?> album,
      Value<int?> durationSeconds,
      Value<String?> artwork,
      Value<String> status,
      Value<String> requestedAt,
      Value<String?> playedAt,
      Value<int> rowid,
    });

class $$DownloadEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $DownloadEntriesTable> {
  $$DownloadEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artists => $composableBuilder(
    column: $table.artists,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestedAt => $composableBuilder(
    column: $table.requestedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $DownloadEntriesTable> {
  $$DownloadEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artists => $composableBuilder(
    column: $table.artists,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artwork => $composableBuilder(
    column: $table.artwork,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestedAt => $composableBuilder(
    column: $table.requestedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $DownloadEntriesTable> {
  $$DownloadEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get videoId =>
      $composableBuilder(column: $table.videoId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artists =>
      $composableBuilder(column: $table.artists, builder: (column) => column);

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get artwork =>
      $composableBuilder(column: $table.artwork, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get requestedAt => $composableBuilder(
    column: $table.requestedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get playedAt =>
      $composableBuilder(column: $table.playedAt, builder: (column) => column);
}

class $$DownloadEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $DownloadEntriesTable,
          DownloadRow,
          $$DownloadEntriesTableFilterComposer,
          $$DownloadEntriesTableOrderingComposer,
          $$DownloadEntriesTableAnnotationComposer,
          $$DownloadEntriesTableCreateCompanionBuilder,
          $$DownloadEntriesTableUpdateCompanionBuilder,
          (
            DownloadRow,
            BaseReferences<_$SpaceDatabase, $DownloadEntriesTable, DownloadRow>,
          ),
          DownloadRow,
          PrefetchHooks Function()
        > {
  $$DownloadEntriesTableTableManager(
    _$SpaceDatabase db,
    $DownloadEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> videoId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artists = const Value.absent(),
                Value<String?> album = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String?> artwork = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> requestedAt = const Value.absent(),
                Value<String?> playedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadEntriesCompanion(
                videoId: videoId,
                title: title,
                artists: artists,
                album: album,
                durationSeconds: durationSeconds,
                artwork: artwork,
                status: status,
                requestedAt: requestedAt,
                playedAt: playedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String videoId,
                required String title,
                required String artists,
                Value<String?> album = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String?> artwork = const Value.absent(),
                required String status,
                required String requestedAt,
                Value<String?> playedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadEntriesCompanion.insert(
                videoId: videoId,
                title: title,
                artists: artists,
                album: album,
                durationSeconds: durationSeconds,
                artwork: artwork,
                status: status,
                requestedAt: requestedAt,
                playedAt: playedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadEntriesTable, DownloadRow>(table),
                  BaseReferences<
                    _$SpaceDatabase,
                    $DownloadEntriesTable,
                    DownloadRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $DownloadEntriesTable,
      DownloadRow,
      $$DownloadEntriesTableFilterComposer,
      $$DownloadEntriesTableOrderingComposer,
      $$DownloadEntriesTableAnnotationComposer,
      $$DownloadEntriesTableCreateCompanionBuilder,
      $$DownloadEntriesTableUpdateCompanionBuilder,
      (
        DownloadRow,
        BaseReferences<_$SpaceDatabase, $DownloadEntriesTable, DownloadRow>,
      ),
      DownloadRow,
      PrefetchHooks Function()
    >;
typedef $$DownloadArtworkEntriesTableCreateCompanionBuilder =
    DownloadArtworkEntriesCompanion Function({
      required String uri,
      required Uint8List image,
      Value<int> rowid,
    });
typedef $$DownloadArtworkEntriesTableUpdateCompanionBuilder =
    DownloadArtworkEntriesCompanion Function({
      Value<String> uri,
      Value<Uint8List> image,
      Value<int> rowid,
    });

class $$DownloadArtworkEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $DownloadArtworkEntriesTable> {
  $$DownloadArtworkEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadArtworkEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $DownloadArtworkEntriesTable> {
  $$DownloadArtworkEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadArtworkEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $DownloadArtworkEntriesTable> {
  $$DownloadArtworkEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uri =>
      $composableBuilder(column: $table.uri, builder: (column) => column);

  GeneratedColumn<Uint8List> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);
}

class $$DownloadArtworkEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $DownloadArtworkEntriesTable,
          DownloadArtworkRow,
          $$DownloadArtworkEntriesTableFilterComposer,
          $$DownloadArtworkEntriesTableOrderingComposer,
          $$DownloadArtworkEntriesTableAnnotationComposer,
          $$DownloadArtworkEntriesTableCreateCompanionBuilder,
          $$DownloadArtworkEntriesTableUpdateCompanionBuilder,
          (
            DownloadArtworkRow,
            BaseReferences<
              _$SpaceDatabase,
              $DownloadArtworkEntriesTable,
              DownloadArtworkRow
            >,
          ),
          DownloadArtworkRow,
          PrefetchHooks Function()
        > {
  $$DownloadArtworkEntriesTableTableManager(
    _$SpaceDatabase db,
    $DownloadArtworkEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadArtworkEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DownloadArtworkEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DownloadArtworkEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> uri = const Value.absent(),
                Value<Uint8List> image = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadArtworkEntriesCompanion(
                uri: uri,
                image: image,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uri,
                required Uint8List image,
                Value<int> rowid = const Value.absent(),
              }) => DownloadArtworkEntriesCompanion.insert(
                uri: uri,
                image: image,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadArtworkEntriesTable, DownloadArtworkRow>(
                    table,
                  ),
                  BaseReferences<
                    _$SpaceDatabase,
                    $DownloadArtworkEntriesTable,
                    DownloadArtworkRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadArtworkEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $DownloadArtworkEntriesTable,
      DownloadArtworkRow,
      $$DownloadArtworkEntriesTableFilterComposer,
      $$DownloadArtworkEntriesTableOrderingComposer,
      $$DownloadArtworkEntriesTableAnnotationComposer,
      $$DownloadArtworkEntriesTableCreateCompanionBuilder,
      $$DownloadArtworkEntriesTableUpdateCompanionBuilder,
      (
        DownloadArtworkRow,
        BaseReferences<
          _$SpaceDatabase,
          $DownloadArtworkEntriesTable,
          DownloadArtworkRow
        >,
      ),
      DownloadArtworkRow,
      PrefetchHooks Function()
    >;
typedef $$DownloadLyricsEntriesTableCreateCompanionBuilder =
    DownloadLyricsEntriesCompanion Function({
      required String videoId,
      Value<String?> lyrics,
      required String askedAt,
      Value<int> rowid,
    });
typedef $$DownloadLyricsEntriesTableUpdateCompanionBuilder =
    DownloadLyricsEntriesCompanion Function({
      Value<String> videoId,
      Value<String?> lyrics,
      Value<String> askedAt,
      Value<int> rowid,
    });

class $$DownloadLyricsEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $DownloadLyricsEntriesTable> {
  $$DownloadLyricsEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lyrics => $composableBuilder(
    column: $table.lyrics,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get askedAt => $composableBuilder(
    column: $table.askedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadLyricsEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $DownloadLyricsEntriesTable> {
  $$DownloadLyricsEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lyrics => $composableBuilder(
    column: $table.lyrics,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get askedAt => $composableBuilder(
    column: $table.askedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadLyricsEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $DownloadLyricsEntriesTable> {
  $$DownloadLyricsEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get videoId =>
      $composableBuilder(column: $table.videoId, builder: (column) => column);

  GeneratedColumn<String> get lyrics =>
      $composableBuilder(column: $table.lyrics, builder: (column) => column);

  GeneratedColumn<String> get askedAt =>
      $composableBuilder(column: $table.askedAt, builder: (column) => column);
}

class $$DownloadLyricsEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $DownloadLyricsEntriesTable,
          DownloadLyricsRow,
          $$DownloadLyricsEntriesTableFilterComposer,
          $$DownloadLyricsEntriesTableOrderingComposer,
          $$DownloadLyricsEntriesTableAnnotationComposer,
          $$DownloadLyricsEntriesTableCreateCompanionBuilder,
          $$DownloadLyricsEntriesTableUpdateCompanionBuilder,
          (
            DownloadLyricsRow,
            BaseReferences<
              _$SpaceDatabase,
              $DownloadLyricsEntriesTable,
              DownloadLyricsRow
            >,
          ),
          DownloadLyricsRow,
          PrefetchHooks Function()
        > {
  $$DownloadLyricsEntriesTableTableManager(
    _$SpaceDatabase db,
    $DownloadLyricsEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadLyricsEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DownloadLyricsEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DownloadLyricsEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> videoId = const Value.absent(),
                Value<String?> lyrics = const Value.absent(),
                Value<String> askedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadLyricsEntriesCompanion(
                videoId: videoId,
                lyrics: lyrics,
                askedAt: askedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String videoId,
                Value<String?> lyrics = const Value.absent(),
                required String askedAt,
                Value<int> rowid = const Value.absent(),
              }) => DownloadLyricsEntriesCompanion.insert(
                videoId: videoId,
                lyrics: lyrics,
                askedAt: askedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadLyricsEntriesTable, DownloadLyricsRow>(
                    table,
                  ),
                  BaseReferences<
                    _$SpaceDatabase,
                    $DownloadLyricsEntriesTable,
                    DownloadLyricsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadLyricsEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $DownloadLyricsEntriesTable,
      DownloadLyricsRow,
      $$DownloadLyricsEntriesTableFilterComposer,
      $$DownloadLyricsEntriesTableOrderingComposer,
      $$DownloadLyricsEntriesTableAnnotationComposer,
      $$DownloadLyricsEntriesTableCreateCompanionBuilder,
      $$DownloadLyricsEntriesTableUpdateCompanionBuilder,
      (
        DownloadLyricsRow,
        BaseReferences<
          _$SpaceDatabase,
          $DownloadLyricsEntriesTable,
          DownloadLyricsRow
        >,
      ),
      DownloadLyricsRow,
      PrefetchHooks Function()
    >;
typedef $$ListeningEventEntriesTableCreateCompanionBuilder =
    ListeningEventEntriesCompanion Function({
      required String eventId,
      required String videoId,
      required String title,
      required String artists,
      required String startedAtLocal,
      required int utcOffsetMinutes,
      required int listenedMs,
      required bool qualified,
      Value<int> rowid,
    });
typedef $$ListeningEventEntriesTableUpdateCompanionBuilder =
    ListeningEventEntriesCompanion Function({
      Value<String> eventId,
      Value<String> videoId,
      Value<String> title,
      Value<String> artists,
      Value<String> startedAtLocal,
      Value<int> utcOffsetMinutes,
      Value<int> listenedMs,
      Value<bool> qualified,
      Value<int> rowid,
    });

class $$ListeningEventEntriesTableFilterComposer
    extends Composer<_$SpaceDatabase, $ListeningEventEntriesTable> {
  $$ListeningEventEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artists => $composableBuilder(
    column: $table.artists,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedAtLocal => $composableBuilder(
    column: $table.startedAtLocal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listenedMs => $composableBuilder(
    column: $table.listenedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get qualified => $composableBuilder(
    column: $table.qualified,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ListeningEventEntriesTableOrderingComposer
    extends Composer<_$SpaceDatabase, $ListeningEventEntriesTable> {
  $$ListeningEventEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoId => $composableBuilder(
    column: $table.videoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artists => $composableBuilder(
    column: $table.artists,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedAtLocal => $composableBuilder(
    column: $table.startedAtLocal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listenedMs => $composableBuilder(
    column: $table.listenedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get qualified => $composableBuilder(
    column: $table.qualified,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListeningEventEntriesTableAnnotationComposer
    extends Composer<_$SpaceDatabase, $ListeningEventEntriesTable> {
  $$ListeningEventEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get videoId =>
      $composableBuilder(column: $table.videoId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artists =>
      $composableBuilder(column: $table.artists, builder: (column) => column);

  GeneratedColumn<String> get startedAtLocal => $composableBuilder(
    column: $table.startedAtLocal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get listenedMs => $composableBuilder(
    column: $table.listenedMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get qualified =>
      $composableBuilder(column: $table.qualified, builder: (column) => column);
}

class $$ListeningEventEntriesTableTableManager
    extends
        RootTableManager<
          _$SpaceDatabase,
          $ListeningEventEntriesTable,
          ListeningEventRow,
          $$ListeningEventEntriesTableFilterComposer,
          $$ListeningEventEntriesTableOrderingComposer,
          $$ListeningEventEntriesTableAnnotationComposer,
          $$ListeningEventEntriesTableCreateCompanionBuilder,
          $$ListeningEventEntriesTableUpdateCompanionBuilder,
          (
            ListeningEventRow,
            BaseReferences<
              _$SpaceDatabase,
              $ListeningEventEntriesTable,
              ListeningEventRow
            >,
          ),
          ListeningEventRow,
          PrefetchHooks Function()
        > {
  $$ListeningEventEntriesTableTableManager(
    _$SpaceDatabase db,
    $ListeningEventEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListeningEventEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ListeningEventEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ListeningEventEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> videoId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artists = const Value.absent(),
                Value<String> startedAtLocal = const Value.absent(),
                Value<int> utcOffsetMinutes = const Value.absent(),
                Value<int> listenedMs = const Value.absent(),
                Value<bool> qualified = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListeningEventEntriesCompanion(
                eventId: eventId,
                videoId: videoId,
                title: title,
                artists: artists,
                startedAtLocal: startedAtLocal,
                utcOffsetMinutes: utcOffsetMinutes,
                listenedMs: listenedMs,
                qualified: qualified,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String videoId,
                required String title,
                required String artists,
                required String startedAtLocal,
                required int utcOffsetMinutes,
                required int listenedMs,
                required bool qualified,
                Value<int> rowid = const Value.absent(),
              }) => ListeningEventEntriesCompanion.insert(
                eventId: eventId,
                videoId: videoId,
                title: title,
                artists: artists,
                startedAtLocal: startedAtLocal,
                utcOffsetMinutes: utcOffsetMinutes,
                listenedMs: listenedMs,
                qualified: qualified,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListeningEventEntriesTable, ListeningEventRow>(
                    table,
                  ),
                  BaseReferences<
                    _$SpaceDatabase,
                    $ListeningEventEntriesTable,
                    ListeningEventRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListeningEventEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$SpaceDatabase,
      $ListeningEventEntriesTable,
      ListeningEventRow,
      $$ListeningEventEntriesTableFilterComposer,
      $$ListeningEventEntriesTableOrderingComposer,
      $$ListeningEventEntriesTableAnnotationComposer,
      $$ListeningEventEntriesTableCreateCompanionBuilder,
      $$ListeningEventEntriesTableUpdateCompanionBuilder,
      (
        ListeningEventRow,
        BaseReferences<
          _$SpaceDatabase,
          $ListeningEventEntriesTable,
          ListeningEventRow
        >,
      ),
      ListeningEventRow,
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
  $$LibraryPlaylistEntriesTableTableManager get libraryPlaylistEntries =>
      $$LibraryPlaylistEntriesTableTableManager(
        _db,
        _db.libraryPlaylistEntries,
      );
  $$LikedTrackEntriesTableTableManager get likedTrackEntries =>
      $$LikedTrackEntriesTableTableManager(_db, _db.likedTrackEntries);
  $$KeptPlaylistEntriesTableTableManager get keptPlaylistEntries =>
      $$KeptPlaylistEntriesTableTableManager(_db, _db.keptPlaylistEntries);
  $$PlaylistTrackEntriesTableTableManager get playlistTrackEntries =>
      $$PlaylistTrackEntriesTableTableManager(_db, _db.playlistTrackEntries);
  $$PendingChangeEntriesTableTableManager get pendingChangeEntries =>
      $$PendingChangeEntriesTableTableManager(_db, _db.pendingChangeEntries);
  $$PlaylistImageEntriesTableTableManager get playlistImageEntries =>
      $$PlaylistImageEntriesTableTableManager(_db, _db.playlistImageEntries);
  $$SavedItemEntriesTableTableManager get savedItemEntries =>
      $$SavedItemEntriesTableTableManager(_db, _db.savedItemEntries);
  $$DownloadEntriesTableTableManager get downloadEntries =>
      $$DownloadEntriesTableTableManager(_db, _db.downloadEntries);
  $$DownloadArtworkEntriesTableTableManager get downloadArtworkEntries =>
      $$DownloadArtworkEntriesTableTableManager(
        _db,
        _db.downloadArtworkEntries,
      );
  $$DownloadLyricsEntriesTableTableManager get downloadLyricsEntries =>
      $$DownloadLyricsEntriesTableTableManager(_db, _db.downloadLyricsEntries);
  $$ListeningEventEntriesTableTableManager get listeningEventEntries =>
      $$ListeningEventEntriesTableTableManager(_db, _db.listeningEventEntries);
}
