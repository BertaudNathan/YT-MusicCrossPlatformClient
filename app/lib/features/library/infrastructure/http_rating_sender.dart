import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_track_ratings.dart';

/// Envoie au compte un titre aimé (`PUT`) ou plus aimé (`DELETE`)
/// `/v1/library/liked-tracks/{videoId}`, avec le client HTTP authentifié.
/// Les deux sont idempotents : les rejouer ne change rien.
final class HttpRatingSender implements ChangeSender {
  const new(this._dio);

  final Dio _dio;

  @override
  Future<SendOutcome> send(PendingChange change) async {
    final rating = trackRatingOf(change);
    if (rating == null) return SendOutcome.rejected;
    final path = '/v1/library/liked-tracks/${rating.track.id.value}';
    try {
      await _dio.request<void>(
        path,
        options: Options(method: rating.liked ? 'PUT' : 'DELETE'),
      );
    } on DioException catch (error) {
      return _outcomeOf(error);
    }
    return SendOutcome.sent;
  }

  /// Selon docs/api/erreurs.md : seul un refus définitif abandonne l'envoi.
  static SendOutcome _outcomeOf(DioException error) {
    // L'intercepteur refuse d'envoyer une requête sans jeton valide.
    if (error.error is Failure) return SendOutcome.signedOut;
    return switch (error.response?.statusCode) {
      401 => SendOutcome.signedOut,
      400 || 404 || 422 => SendOutcome.rejected,
      _ => SendOutcome.retryLater,
    };
  }
}
