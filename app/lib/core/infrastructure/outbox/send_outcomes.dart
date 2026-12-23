import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';

/// Issue d'un envoi qui a échoué, selon docs/api/erreurs.md : seul un refus
/// définitif (requête invalide, élément disparu, refus de YouTube) abandonne
/// l'envoi.
SendOutcome sendOutcomeOf(DioException error) {
  // L'intercepteur refuse d'envoyer une requête sans jeton valide.
  if (error.error is Failure) return SendOutcome.signedOut;
  return switch (error.response?.statusCode) {
    401 => SendOutcome.signedOut,
    400 || 404 || 409 || 422 => SendOutcome.rejected,
    _ => SendOutcome.retryLater,
  };
}
