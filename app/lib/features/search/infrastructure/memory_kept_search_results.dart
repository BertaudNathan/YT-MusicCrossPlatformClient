import 'package:ytmusic_client/features/search/domain/kept_search_results.dart';

/// Résultats gardés en mémoire, le temps de la session : sans espace local
/// (web).
final class MemoryKeptSearchResults implements KeptSearchResults {
  final _entries = <SearchKey, KeptResults>{};

  @override
  Future<KeptResults?> find(SearchKey key) async => _entries[key];

  @override
  Future<void> keep(SearchKey key, KeptResults kept) async => _entries[key] = (
    results: List.unmodifiable(kept.results),
    keptAt: kept.keptAt,
  );

  @override
  Future<void> forget(String foldedText) async =>
      _entries.removeWhere((key, _) => key.text == foldedText);

  @override
  Future<void> dropKeptUntil(DateTime limit) async =>
      _entries.removeWhere((_, kept) => !kept.keptAt.isAfter(limit));

  @override
  Future<void> clear() async => _entries.clear();
}
