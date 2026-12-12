import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

/// Recherche proposée pendant la saisie (US-SEARCH-02) : une recherche
/// récente du compte, ou une suggestion de YouTube Music.
@immutable
final class SearchSuggestion {
  const new(this.query, {required this.recent});

  /// Nombre de suggestions montrées au plus.
  static const max = 10;

  final SearchQuery query;

  /// Vient des recherches récentes, gardées sur l'appareil.
  final bool recent;

  @override
  bool operator ==(Object other) =>
      other is SearchSuggestion &&
      other.query == query &&
      other.recent == recent;

  @override
  int get hashCode => Object.hash(query, recent);
}
