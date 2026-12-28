import 'package:ytmusic_client/features/search/domain/recent_searches.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

/// Garde une recherche validée par l'utilisateur dans ses recherches
/// récentes (US-SEARCH-01), même hors-ligne, pour la relancer plus tard.
final class RememberSearch {
  const new(this._recent);

  final RecentSearches _recent;

  Future<void> call(SearchQuery query) => _recent.remember(query);
}
