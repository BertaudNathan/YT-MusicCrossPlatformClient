import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_search.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/search_result_mapper.dart';

/// Recherche par `GET /v1/search`, avec le client HTTP authentifié : un jeton
/// refusé y est renouvelé une fois avant d'abandonner.
final class HttpCatalogSearch implements CatalogSearch {
  const new(this._dio);

  final Dio _dio;

  @override
  Future<Result<List<SearchResult>, SearchFailure>> search(
    SearchQuery query,
    SearchFilter filter, {
    required String languageCode,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        '/v1/search',
        // Paramètres encodés par Dio : jamais d'URL construite à la main (A03).
        queryParameters: {'q': query.text, 'filter': filter.apiValue},
        options: Options(headers: {'Accept-Language': languageCode}),
      );
      final results = searchResultsFrom(response.data);
      return results == null
          ? const Err(SearchFailure.unexpected)
          : Success(results);
    } on DioException catch (error) {
      return Err(_failureOf(error));
    }
  }
}

SearchFailure _failureOf(DioException error) {
  if (error.error is Failure) return SearchFailure.signedOut;
  return switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => SearchFailure.offline,
    _ => switch (error.response?.statusCode) {
      401 => SearchFailure.signedOut,
      502 || 503 => SearchFailure.unavailable,
      _ => SearchFailure.unexpected,
    },
  };
}
