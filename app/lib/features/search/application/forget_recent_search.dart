import 'package:ytmusic_client/features/search/application/search_result_cache.dart';
import 'package:ytmusic_client/features/search/domain/recent_searches.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

/// Efface une recherche récente et ses résultats gardés (US-SEARCH-01).
final class ForgetRecentSearch {
  const new(this._recent, this._cache);

  final RecentSearches _recent;
  final SearchResultCache _cache;

  Future<void> call(SearchQuery query) async {
    await _cache.forget(query);
    await _recent.forget(query);
  }
}
