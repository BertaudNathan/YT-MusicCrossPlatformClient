import 'package:ytmusic_client/features/search/domain/recent_searches.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

/// Efface une recherche récente (US-SEARCH-01).
final class ForgetRecentSearch {
  const new(this._recent);

  final RecentSearches _recent;

  Future<void> call(SearchQuery query) => _recent.forget(query);
}
