import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';

/// Échec d'une requête au catalogue (recherche ou pages), selon
/// docs/api/erreurs.md.
SearchFailure catalogFailureOf(DioException error) {
  if (error.error is Failure) return SearchFailure.signedOut;
  return switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => SearchFailure.offline,
    _ => switch (error.response?.statusCode) {
      401 => SearchFailure.signedOut,
      404 => SearchFailure.notFound,
      502 || 503 => SearchFailure.unavailable,
      _ => SearchFailure.unexpected,
    },
  };
}
