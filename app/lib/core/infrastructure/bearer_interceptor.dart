import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';

/// Rejoue une requête (en pratique `Dio.fetch`).
typedef RequestReplay = Future<Response<dynamic>> Function(RequestOptions);

/// Envoie le jeton d'accès (`Authorization: Bearer`) à chaque requête. Si le
/// serveur le refuse (401), le jeton est renouvelé et la requête rejouée une
/// seule fois.
///
/// Sans jeton valide, la requête ne part pas : l'erreur porte la [Failure] de
/// la session ([DioException.error]). Le jeton n'apparaît jamais dans une URL
/// ni dans un journal (securite.md, A09).
final class BearerInterceptor extends Interceptor {
  new(this._tokens, {required this._retry});

  final AccessTokenSource _tokens;
  final RequestReplay _retry;

  static const _tokenKey = 'auth.token';
  static const _replayedKey = 'auth.replayed';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    switch (await _tokens.accessToken()) {
      case Success(value: final token):
        handler.next(_authorize(options, token));
      case Err(:final failure):
        handler.reject(_refused(options, failure));
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final sent = options.extra[_tokenKey];
    final isRetryable =
        err.response?.statusCode == 401 &&
        sent is String &&
        options.extra[_replayedKey] != true;
    if (!isRetryable) return handler.next(err);
    switch (await _tokens.renewAfterRejection(sent)) {
      case Err(:final failure):
        handler.next(_refused(options, failure));
      case Success():
        await _replay(options, handler);
    }
  }

  Future<void> _replay(
    RequestOptions options,
    ErrorInterceptorHandler handler,
  ) async {
    options.extra[_replayedKey] = true;
    try {
      // Le rejeu repasse par [onRequest], qui pose le jeton renouvelé.
      handler.resolve(await _retry(options));
    } on DioException catch (error) {
      handler.next(error);
    }
  }

  static RequestOptions _authorize(RequestOptions options, String token) {
    options.headers['Authorization'] = 'Bearer $token';
    options.extra[_tokenKey] = token;
    return options;
  }

  static DioException _refused(RequestOptions options, Failure failure) =>
      DioException(requestOptions: options, error: failure);
}
