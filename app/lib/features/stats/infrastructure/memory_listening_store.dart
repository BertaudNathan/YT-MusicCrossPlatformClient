import 'dart:async';

import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';

/// Historique en mémoire, le temps de la session : sur le web, rien n'est
/// écrit.
final class MemoryListeningStore implements ListeningStore {
  final _events = <ListeningEventId, ListeningEvent>{};
  final _changes = StreamController<void>.broadcast(sync: true);

  @override
  Future<void> save(ListeningEvent event) async {
    _events[event.id] = event;
    _changes.add(null);
  }

  @override
  Future<List<ListeningEvent>> ofYear(int year) async => _ofYear(year);

  @override
  Stream<List<ListeningEvent>> watchYear(int year) =>
      _watch(() => _ofYear(year));

  @override
  Future<List<int>> years() async => _years();

  @override
  Stream<List<int>> watchYears() => _watch(_years);

  List<int> _years() =>
      {for (final event in _events.values) event.year}.toList()
        ..sort((a, b) => b - a);

  Stream<T> _watch<T>(T Function() read) => Stream.multi((out) {
    out.add(read());
    final changes = _changes.stream.listen((_) => out.add(read()));
    out.onCancel = changes.cancel;
  });

  List<ListeningEvent> _ofYear(int year) => [
    for (final event in _events.values)
      if (event.year == year) event,
  ]..sort((a, b) => a.startedAt.compareTo(b.startedAt));

  @override
  Future<void> erase(ListeningScope scope) async {
    _events.removeWhere((_, event) => scope.covers(event));
    _changes.add(null);
  }

  @override
  Future<void> removeBefore(int year) async {
    _events.removeWhere((_, event) => event.year < year);
    _changes.add(null);
  }
}
