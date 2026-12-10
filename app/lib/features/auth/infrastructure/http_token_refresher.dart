import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/session_failure.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';
import 'package:ytmusic_client/features/auth/domain/token_refresher.dart';

typedef _Outcome = Result<SessionTokens, SessionFailure>;

/// Rafraîchissement via `POST /v1/auth/refresh` (ADR 0003).
///
/// Utilise le client HTTP sans jeton : passer par l'intercepteur
/// d'authentification bouclerait sur lui-même.
final class HttpTokenRefresher implements TokenRefresher {
  const new(this._dio, this._clock);

  final Dio _dio;
  final Clock _clock;

  @override
  Future<Result<SessionTokens, SessionFailure>> refresh(
    String refreshToken,
  ) async {
    try {
      final response = await _dio.post<Map<String, Object?>>(
        '/v1/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      return _tokens(response.data);
    } on DioException catch (error) {
      return Err(_failureOf(error));
    }
  }

  _Outcome _tokens(Map<String, Object?>? json) {
    if (json case {
      'accessToken': final String accessToken,
      'expiresIn': final int expiresIn,
      'refreshToken': final String? refreshToken,
    }) {
      return SessionTokens.create(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresInSeconds: expiresIn,
        now: _clock.now(),
      ).fold(Success.new, (_) => const Err(SessionFailure.unexpected));
    }
    return const Err(SessionFailure.unexpected);
  }
}

SessionFailure _failureOf(DioException error) {
  return switch ((error.type, error.response?.statusCode)) {
    (DioExceptionType.badResponse, 401) => SessionFailure.expired,
    (DioExceptionType.badResponse, 502 || 503) => SessionFailure.unavailable,
    (DioExceptionType.badResponse, _) => SessionFailure.unexpected,
    (DioExceptionType.cancel || DioExceptionType.unknown, _) =>
      SessionFailure.unexpected,
    _ => SessionFailure.network,
  };
}
