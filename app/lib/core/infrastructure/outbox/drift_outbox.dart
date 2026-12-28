import 'package:drift/drift.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/change_ids.dart';

/// File d'envoi dans la base chiffrée de l'espace du compte (ADR 0006) :
/// rien n'est perdu à la fermeture de l'app ni sans réseau.
final class DriftOutbox implements Outbox {
  const new(this._db);

  final SpaceDatabase _db;

  @override
  Future<void> put({
    required String operation,
    required String target,
    required String payload,
    required DateTime at,
  }) => _db.transaction(() async {
    await (_db.delete(_db.pendingChangeEntries)..where(
          (row) => row.operation.equals(operation) & row.target.equals(target),
        ))
        .go();
    await _db
        .into(_db.pendingChangeEntries)
        .insert(
          PendingChangeEntriesCompanion.insert(
            id: newChangeId(),
            operation: operation,
            target: target,
            payload: payload,
            createdAt: at.toUtc().toIso8601String(),
            attempts: 0,
            failed: false,
          ),
        );
  });

  @override
  Stream<List<PendingChange>> watch() => _ordered().watch().map(
    (rows) => [for (final row in rows) ?_changeOf(row)],
  );

  @override
  Future<List<PendingChange>> pending() async => [
    for (final row in await _ordered().get())
      if (!row.failed) ?_changeOf(row),
  ];

  @override
  Future<void> remove(String id) => (_db.delete(
    _db.pendingChangeEntries,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> postpone(String id, {required DateTime until}) =>
      _db.customUpdate(
        'UPDATE pending_changes SET attempts = attempts + 1, '
        'next_attempt_at = ? WHERE id = ?',
        variables: [
          Variable.withString(until.toUtc().toIso8601String()),
          Variable.withString(id),
        ],
        updates: {_db.pendingChangeEntries},
      );

  @override
  Future<void> markFailed(String id) =>
      (_db.update(_db.pendingChangeEntries)..where((row) => row.id.equals(id)))
          .write(const PendingChangeEntriesCompanion(failed: Value(true)));

  @override
  Future<void> retry(String id) =>
      (_db.update(
        _db.pendingChangeEntries,
      )..where((row) => row.id.equals(id))).write(
        const PendingChangeEntriesCompanion(
          attempts: Value(0),
          nextAttemptAt: Value(null),
          failed: Value(false),
        ),
      );

  SimpleSelectStatement<$PendingChangeEntriesTable, PendingChangeRow>
  _ordered() => _db.select(_db.pendingChangeEntries)
    // Rang d'insertion : deux modifications peuvent avoir la même heure.
    ..orderBy([(_) => OrderingTerm.asc(const CustomExpression<int>('rowid'))]);

  /// Relue comme toute entrée externe : une ligne illisible est ignorée.
  static PendingChange? _changeOf(PendingChangeRow row) {
    final created = DateTime.tryParse(row.createdAt);
    if (created == null) return null;
    final next = row.nextAttemptAt;
    return PendingChange(
      id: row.id,
      operation: row.operation,
      target: row.target,
      payload: row.payload,
      createdAt: created.toUtc(),
      attempts: row.attempts,
      nextAttemptAt: next == null ? null : DateTime.tryParse(next)?.toUtc(),
      failed: row.failed,
    );
  }
}
