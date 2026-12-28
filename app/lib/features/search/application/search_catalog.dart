import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/application/search_result_cache.dart';
import 'package:ytmusic_client/features/search/domain/catalog_search.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Cherche dans le catalogue (US-SEARCH-01). Les résultats encore frais
/// d'une recherche récente sont repris du cache, sans réseau ; ceux d'une
/// recherche gardée (`keep`) y entrent.
final class SearchCatalog {
  const new(this._catalog, this._cache);

  final CatalogSearch _catalog;
  final SearchResultCache _cache;

  Future<Result<List<SearchResult>, SearchFailure>> call(
    SearchQuery query,
    SearchFilter filter, {
    required String languageCode,
    bool keep = false,
  }) async {
    final kept = await _cache.find(query, filter, languageCode);
    if (kept != null) return Success(kept);
    final outcome = await _catalog.search(
      query,
      filter,
      languageCode: languageCode,
    );
    if (outcome case Success(value: final results) when keep) {
      await _cache.keep(query, filter, languageCode, results);
    }
    return outcome;
  }
}
