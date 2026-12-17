import 'dart:async';

import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/change_ids.dart';

/// File d'envoi gardée le temps de la session, quand l'appareil n'a pas
/// d'espace local chiffré (web, ADR 0006) : rien n'est écrit.
final class MemoryOutbox implements Outbox {
  final _changes = <PendingChange>[];
  final _updates = StreamController<void>.broadcast();

  @override
  Future<void> put({
    required String operation,
    required String target,
    required String payload,
    required DateTime at,
  }) async {
    _changes
      ..removeWhere(
        (c) => c.operation == operation && c.target == target && !c.failed,
      )
      ..add(
        PendingChange(
          id: newChangeId(),
          operation: operation,
          target: target,
          payload: payload,
          createdAt: at.toUtc(),
        ),
      );
    _updates.add(null);
  }

  @override
  Stream<List<PendingChange>> watch() {
    StreamSubscription<void>? updates;
    late final StreamController<List<PendingChange>> watcher;
    watcher = StreamController(
      onListen: () {
        watcher.add(List.unmodifiable(_changes));
        updates = _updates.stream.listen(
          (_) => watcher.add(List.unmodifiable(_changes)),
        );
      },
      onCancel: () => updates?.cancel(),
    );
    return watcher.stream;
  }

  @override
  Future<List<PendingChange>> pending() async => [
    for (final change in _changes)
      if (!change.failed) change,
  ];

  @override
  Future<void> remove(String id) async => _edit(id, (_) => null);

  @override
  Future<void> postpone(String id, {required DateTime until}) async =>
      _edit(id, (c) => _copy(c, attempts: c.attempts + 1, next: until));

  @override
  Future<void> markFailed(String id) async =>
      _edit(id, (c) => _copy(c, attempts: c.attempts, failed: true));

  @override
  Future<void> retry(String id) async => _edit(
    id,
    (c) => PendingChange(
      id: c.id,
      operation: c.operation,
      target: c.target,
      payload: c.payload,
      createdAt: c.createdAt,
    ),
  );

  void _edit(String id, PendingChange? Function(PendingChange) change) {
    final index = _changes.indexWhere((c) => c.id == id);
    if (index < 0) return;
    final edited = change(_changes[index]);
    if (edited == null) {
      _changes.removeAt(index);
    } else {
      _changes[index] = edited;
    }
    _updates.add(null);
  }

  static PendingChange _copy(
    PendingChange change, {
    required int attempts,
    DateTime? next,
    bool failed = false,
  }) => PendingChange(
    id: change.id,
    operation: change.operation,
    target: change.target,
    payload: change.payload,
    createdAt: change.createdAt,
    attempts: attempts,
    nextAttemptAt: next ?? change.nextAttemptAt,
    failed: failed,
  );
}
