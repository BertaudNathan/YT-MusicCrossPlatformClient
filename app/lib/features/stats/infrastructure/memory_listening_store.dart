import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';

/// Historique en mémoire, le temps de la session : sur le web, rien n'est
/// écrit.
final class MemoryListeningStore implements ListeningStore {
  final _events = <ListeningEventId, ListeningEvent>{};

  @override
  Future<void> save(ListeningEvent event) async => _events[event.id] = event;

  @override
  Future<List<ListeningEvent>> ofYear(int year) async => [
    for (final event in _events.values)
      if (event.year == year) event,
  ]..sort((a, b) => a.startedAt.compareTo(b.startedAt));

  @override
  Future<void> clear() async => _events.clear();

  @override
  Future<void> removeBefore(int year) async =>
      _events.removeWhere((_, event) => event.year < year);
}
