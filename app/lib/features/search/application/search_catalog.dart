import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_search.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Cherche dans le catalogue (US-SEARCH-01), sans rien garder : une
/// recherche faite pendant la saisie n'entre pas dans l'historique.
final class SearchCatalog {
  const new(this._catalog);

  final CatalogSearch _catalog;

  Future<Result<List<SearchResult>, SearchFailure>> call(
    SearchQuery query,
    SearchFilter filter, {
    required String languageCode,
  }) => _catalog.search(query, filter, languageCode: languageCode);
}
