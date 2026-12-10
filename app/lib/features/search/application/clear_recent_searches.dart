import 'package:ytmusic_client/features/search/domain/recent_searches.dart';

/// Efface toutes les recherches récentes (US-SEARCH-01).
final class ClearRecentSearches {
  const new(this._recent);

  final RecentSearches _recent;

  Future<void> call() => _recent.clear();
}
