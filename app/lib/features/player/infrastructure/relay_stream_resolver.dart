import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Audio relayé par le serveur, `GET /v1/streams/{videoId}` (ADR 0011).
///
/// Le titre est d'abord préparé (`HEAD`) : le serveur le résout et attend que
/// YouTube le serve, ce qui peut dépasser la patience du lecteur (5 s pour
/// mpv). Le lecteur ne reçoit l'adresse qu'une fois le flux prêt.
///
/// Le jeton d'accès part dans l'en-tête `Authorization`, jamais dans
/// l'adresse (securite.md, A09).
final class RelayStreamResolver implements StreamResolver {
  /// `mp4Only` : AAC seulement, pour les lecteurs qui ne lisent pas l'Opus.
  new(this._tokens, this._dio, {required this._mp4Only});

  /// Résolution (quelques secondes) puis attente de YouTube (jusqu'à ~10 s).
  static const preparationTimeout = Duration(seconds: 30);

  final AccessTokenSource _tokens;
  final Dio _dio;
  final bool _mp4Only;

  @override
  Future<Result<StreamSource, PlaybackFailure>> resolve(TrackId track) async {
    // Sans session valide, le routeur ramène déjà à la connexion.
    return switch (await _tokens.accessToken()) {
      Success(value: final token) => await _prepare(
        StreamSource(
          uri: _streamUri(track),
          headers: {'Authorization': 'Bearer $token'},
        ),
      ),
      Err() => const Err(PlaybackFailure.unexpected),
    };
  }

  Future<Result<StreamSource, PlaybackFailure>> _prepare(
    StreamSource source,
  ) async {
    try {
      await _dio.headUri<void>(
        source.uri,
        options: Options(
          headers: source.headers,
          receiveTimeout: preparationTimeout,
        ),
      );
      return Success(source);
    } on DioException catch (error) {
      return Err(_failureOf(error));
    }
  }

  Uri _streamUri(TrackId track) {
    final base = Uri.parse(_dio.options.baseUrl);
    // Chemin de l'adresse du serveur, sans `/` final (`https://hote/api/`).
    final path = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    return base.replace(
      path: '$path/v1/streams/${track.value}',
      queryParameters: _mp4Only ? const {'container': 'mp4'} : null,
    );
  }
}

PlaybackFailure _failureOf(DioException error) => switch (error.type) {
  DioExceptionType.connectionError ||
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout => PlaybackFailure.offline,
  _ => switch (error.response?.statusCode) {
    404 => PlaybackFailure.unavailable,
    _ => PlaybackFailure.unexpected,
  },
};
