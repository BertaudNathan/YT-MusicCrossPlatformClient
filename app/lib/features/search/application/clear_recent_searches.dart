import 'package:ytmusic_client/features/search/application/search_result_cache.dart';
import 'package:ytmusic_client/features/search/domain/recent_searches.dart';

/// Efface toutes les recherches récentes et leurs résultats gardés
/// (US-SEARCH-01).
final class ClearRecentSearches {
  const new(this._recent, this._cache);

  final RecentSearches _recent;
  final SearchResultCache _cache;

  Future<void> call() async {
    await _cache.clear();
    await _recent.clear();
  }
}
