import 'package:dio/dio.dart';
import 'package:ytmusic_client/features/auth/domain/token_revoker.dart';

/// Révocation par `POST /v1/auth/revoke`, relayée vers Google par le serveur
/// (ADR 0003). Le jeton voyage dans le corps, jamais dans l'URL.
final class HttpTokenRevoker implements TokenRevoker {
  const new(this._dio);

  final Dio _dio;

  @override
  Future<void> revoke(String token) async {
    try {
      await _dio.post<void>('/v1/auth/revoke', data: {'token': token});
    } on DioException {
      // Hors-ligne ou panne : l'utilisateur peut retirer l'accès depuis son
      // compte Google (politique de confidentialité).
    }
  }
}
