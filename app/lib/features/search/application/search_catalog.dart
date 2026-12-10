import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_search.dart';
import 'package:ytmusic_client/features/search/domain/recent_searches.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Cherche dans le catalogue (US-SEARCH-01). La recherche est gardée dans
/// les recherches récentes même hors-ligne, pour la relancer plus tard.
final class SearchCatalog {
  const new(this._catalog, this._recent);

  final CatalogSearch _catalog;
  final RecentSearches _recent;

  Future<Result<List<SearchResult>, SearchFailure>> call(
    SearchQuery query,
    SearchFilter filter, {
    required String languageCode,
  }) async {
    await _recent.remember(query);
    return await _catalog.search(query, filter, languageCode: languageCode);
  }
}
