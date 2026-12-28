import 'dart:async';

import 'package:ytmusic_client/features/search/domain/recent_searches.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

/// Recherches récentes gardées le temps de la session, quand l'appareil n'a
/// pas d'espace local chiffré (web, ADR 0006) : rien n'est écrit.
final class MemoryRecentSearches implements RecentSearches {
  final _changes = StreamController<List<SearchQuery>>.broadcast();
  var _searches = const <SearchQuery>[];

  @override
  Stream<List<SearchQuery>> watch() {
    // L'état courant est donné dès l'abonnement, sans manquer de changement.
    StreamSubscription<List<SearchQuery>>? changes;
    late final StreamController<List<SearchQuery>> watcher;
    watcher = StreamController(
      onListen: () {
        watcher.add(_searches);
        changes = _changes.stream.listen(watcher.add);
      },
      onCancel: () => changes?.cancel(),
    );
    return watcher.stream;
  }

  @override
  Future<void> remember(SearchQuery query) async => _publish(
    [query, ..._without(query)].take(RecentSearches.capacity).toList(),
  );

  @override
  Future<void> forget(SearchQuery query) async => _publish(_without(query));

  @override
  Future<void> clear() async => _publish(const []);

  List<SearchQuery> _without(SearchQuery query) =>
      _searches.where((kept) => !kept.sameAs(query)).toList();

  void _publish(List<SearchQuery> searches) {
    _searches = List.unmodifiable(searches);
    _changes.add(_searches);
  }
}
