import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Résultats des recherches récentes, gardés en mémoire [lifetime] pour les
/// rouvrir sans réseau. Rien n'est écrit sur l'appareil.
final class SearchResultCache {
  new(this._clock);

  /// Durée après laquelle des résultats sont redemandés au serveur.
  static const lifetime = Duration(minutes: 30);

  final Clock _clock;
  final _entries = <_Key, _Entry>{};

  /// Résultats encore frais de [query], sinon `null`.
  List<SearchResult>? find(
    SearchQuery query,
    SearchFilter filter,
    String languageCode,
  ) {
    final key = _keyOf(query, filter, languageCode);
    final entry = _entries[key];
    if (entry == null) return null;
    if (_clock.now().difference(entry.keptAt) < lifetime) return entry.results;
    _entries.remove(key);
    return null;
  }

  /// Garde les résultats de [query].
  void keep(
    SearchQuery query,
    SearchFilter filter,
    String languageCode,
    List<SearchResult> results,
  ) {
    _entries[_keyOf(query, filter, languageCode)] = (
      results: List.unmodifiable(results),
      keptAt: _clock.now(),
    );
  }

  /// Oublie [query], pour tous les filtres et toutes les langues.
  void forget(SearchQuery query) =>
      _entries.removeWhere((key, _) => key.text == _fold(query));

  /// Oublie tout.
  void clear() => _entries.clear();
}

typedef _Key = ({String text, SearchFilter filter, String languageCode});

_Key _keyOf(SearchQuery query, SearchFilter filter, String languageCode) =>
    (text: _fold(query), filter: filter, languageCode: languageCode);

// Même règle que SearchQuery.sameAs : la casse ne compte pas.
String _fold(SearchQuery query) => query.text.toLowerCase();

typedef _Entry = ({List<SearchResult> results, DateTime keptAt});
