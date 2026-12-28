import 'package:ytmusic_client/features/search/domain/catalog_search.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_suggestion.dart';

/// Suggère des recherches pour un début de texte (US-SEARCH-02) : d'abord
/// les recherches récentes (`recent`) qui commencent pareil, gardées sur
/// l'appareil, puis celles de YouTube Music. Sans réseau, les recherches
/// récentes restent.
final class SuggestSearches {
  const new(this._catalog);

  final CatalogSearch _catalog;

  Future<List<SearchSuggestion>> call(
    SearchQuery text, {
    required List<SearchQuery> recent,
    required String languageCode,
  }) async {
    final prefix = text.text.toLowerCase();
    final matching = recent.where(
      (query) => query.text.toLowerCase().startsWith(prefix),
    );
    final online = await _catalog.suggest(text, languageCode: languageCode);
    final candidates = [
      for (final query in matching) SearchSuggestion(query, recent: true),
      for (final query in online.fold(
        (queries) => queries,
        (_) => <SearchQuery>[],
      ))
        SearchSuggestion(query, recent: false),
    ];
    final kept = <SearchSuggestion>[];
    for (final candidate in candidates) {
      final query = candidate.query;
      final known =
          query.sameAs(text) || kept.any((k) => k.query.sameAs(query));
      if (!known) kept.add(candidate);
    }
    return kept.take(SearchSuggestion.max).toList();
  }
}
