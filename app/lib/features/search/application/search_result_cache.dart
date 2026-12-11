import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/features/search/domain/kept_search_results.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Résultats des recherches récentes, gardés [lifetime] pour les rouvrir
/// sans réseau, app fermée puis rouverte comprise. Passé ce délai, ils sont
/// redemandés au serveur et effacés de l'appareil.
final class SearchResultCache {
  new(this._kept, this._clock);

  /// Durée après laquelle des résultats sont redemandés au serveur.
  static const lifetime = Duration(minutes: 30);

  final KeptSearchResults _kept;
  final Clock _clock;

  /// Résultats encore frais de [query], sinon `null`.
  Future<List<SearchResult>?> find(
    SearchQuery query,
    SearchFilter filter,
    String languageCode,
  ) async {
    await forgetStale();
    final kept = await _kept.find(_keyOf(query, filter, languageCode));
    return kept?.results;
  }

  /// Garde les résultats de [query].
  Future<void> keep(
    SearchQuery query,
    SearchFilter filter,
    String languageCode,
    List<SearchResult> results,
  ) => _kept.keep(_keyOf(query, filter, languageCode), (
    results: results,
    keptAt: _clock.now(),
  ));

  /// Efface les résultats périmés (au lancement, puis à chaque recherche).
  Future<void> forgetStale() =>
      _kept.dropKeptUntil(_clock.now().subtract(lifetime));

  /// Oublie [query], pour tous les filtres et toutes les langues.
  Future<void> forget(SearchQuery query) => _kept.forget(_fold(query));

  /// Oublie tout.
  Future<void> clear() => _kept.clear();
}

SearchKey _keyOf(SearchQuery query, SearchFilter filter, String languageCode) =>
    (text: _fold(query), filter: filter, languageCode: languageCode);

// Même règle que SearchQuery.sameAs : la casse ne compte pas.
String _fold(SearchQuery query) => query.text.toLowerCase();
