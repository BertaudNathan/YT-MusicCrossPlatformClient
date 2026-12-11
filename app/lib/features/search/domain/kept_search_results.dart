import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Une recherche : texte en minuscules (la casse ne compte pas), filtre et
/// langue des résultats.
typedef SearchKey = ({String text, SearchFilter filter, String languageCode});

/// Résultats d'une recherche et moment où ils ont été gardés.
typedef KeptResults = ({List<SearchResult> results, DateTime keptAt});

/// Résultats des recherches récentes gardés pour les rouvrir sans réseau
/// (US-SEARCH-01). La durée de validité est la règle de l'application.
abstract interface class KeptSearchResults {
  /// Résultats gardés pour [key], frais ou non ; `null` s'il n'y en a pas.
  Future<KeptResults?> find(SearchKey key);

  /// Garde [kept] pour [key], à la place des précédents.
  Future<void> keep(SearchKey key, KeptResults kept);

  /// Oublie la recherche [foldedText], pour tous les filtres et langues.
  Future<void> forget(String foldedText);

  /// Oublie ce qui a été gardé à [limit] ou avant.
  Future<void> dropKeptUntil(DateTime limit);

  /// Oublie tout.
  Future<void> clear();
}
