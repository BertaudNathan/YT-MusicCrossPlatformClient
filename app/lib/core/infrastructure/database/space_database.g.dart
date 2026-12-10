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

abstract class _$SpaceDatabase extends GeneratedDatabase {
  _$SpaceDatabase(QueryExecutor e) : super(e);
  $SpaceDatabaseManager get managers => $SpaceDatabaseManager(this);
  late final $SpaceSettingsTable spaceSettings = $SpaceSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [spaceSettings];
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

class $SpaceDatabaseManager {
  final _$SpaceDatabase _db;
  $SpaceDatabaseManager(this._db);
  $$SpaceSettingsTableTableManager get spaceSettings =>
      $$SpaceSettingsTableTableManager(_db, _db.spaceSettings);
}
