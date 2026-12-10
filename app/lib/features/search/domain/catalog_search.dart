import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Recherche dans le catalogue YouTube Music, en ligne seulement
/// (offline.md) ; implémentée dans l'infrastructure.
abstract interface class CatalogSearch {
  /// Résultats dans l'ordre de pertinence de YouTube Music, libellés dans
  /// [languageCode] (`fr` ou `en`, sinon anglais).
  Future<Result<List<SearchResult>, SearchFailure>> search(
    SearchQuery query,
    SearchFilter filter, {
    required String languageCode,
  });
}
