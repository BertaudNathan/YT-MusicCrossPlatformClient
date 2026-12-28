import 'package:drift/drift.dart';

/// File d'envoi des modifications faites sur l'appareil (outbox,
/// offline.md), dans l'ordre de leur création.
@DataClassName('PendingChangeRow')
class PendingChangeEntries extends Table {
  @override
  String get tableName => 'pending_changes';

  TextColumn get id => text()();

  TextColumn get operation => text()();

  TextColumn get target => text()();

  TextColumn get payload => text()();

  /// ISO 8601 en UTC.
  TextColumn get createdAt => text()();

  IntColumn get attempts => integer()();

  /// ISO 8601 en UTC.
  TextColumn get nextAttemptAt => text().nullable()();

  BoolColumn get failed => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
