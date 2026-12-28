import 'package:ytmusic_client/features/search/domain/search_query.dart';

/// Recherches récentes du compte, gardées dans son espace local chiffré
/// (US-SEARCH-01, ADR 0006) et effaçables par l'utilisateur.
abstract interface class RecentSearches {
  /// Nombre de recherches gardées : les plus anciennes sont oubliées.
  static const capacity = 10;

  /// Recherches, de la plus récente à la plus ancienne, mises à jour à chaque
  /// changement.
  Stream<List<SearchQuery>> watch();

  /// Place [query] en tête ; une recherche identique à la casse près est
  /// remplacée.
  Future<void> remember(SearchQuery query);

  /// Oublie [query] (à la casse près).
  Future<void> forget(SearchQuery query);

  /// Oublie toutes les recherches.
  Future<void> clear();
}
