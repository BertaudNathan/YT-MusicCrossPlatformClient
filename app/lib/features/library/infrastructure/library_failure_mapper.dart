import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';

/// Échec d'une requête de la bibliothèque, selon docs/api/erreurs.md.
LibraryFailure libraryFailureOf(DioException error) {
  // L'intercepteur refuse d'envoyer une requête sans jeton valide.
  if (error.error is Failure) return LibraryFailure.signedOut;
  return switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => LibraryFailure.offline,
    _ => switch (error.response?.statusCode) {
      401 => LibraryFailure.signedOut,
      404 => LibraryFailure.notFound,
      502 || 503 => LibraryFailure.unavailable,
      _ => LibraryFailure.unexpected,
    },
  };
}
