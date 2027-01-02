import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/stream_address.dart';
import 'package:ytmusic_client/features/auth/domain/session_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';
import 'package:ytmusic_client/features/player/infrastructure/stream_preparations.dart';

/// Audio relayé par le serveur, `GET /v1/streams/{videoId}` (ADR 0011).
///
/// Chaque titre est d'abord préparé (`HEAD`) : le serveur le résout et attend
/// que YouTube le serve, ce qui peut dépasser la patience du lecteur (5 s
/// pour mpv). Les titres autour du titre en cours sont préparés d'avance ; le
/// lecteur ne reçoit une adresse qu'une fois le flux prêt.
///
/// Le jeton d'accès part dans l'en-tête `Authorization`, jamais dans
/// l'adresse (securite.md, A09). Il est relu à chaque lecture : une
/// préparation ancienne ne sert jamais un jeton expiré.
final class RelayStreamResolver implements StreamResolver {
  /// `mp4Only` : AAC seulement, pour les lecteurs qui ne lisent pas l'Opus.
  /// La qualité est relue à chaque adresse : elle suit le réseau du moment
  /// (US-PLAYER-05).
  new(
    this._tokens,
    this._dio, {
    required this._mp4Only,
    this._quality = _best,
    Clock clock = const SystemClock(),
  }) {
    _preparations = StreamPreparations(_prepare, clock: clock);
  }

  /// Résolution (quelques secondes) puis attente de YouTube (jusqu'à ~10 s).
  static const preparationTimeout = Duration(seconds: 30);

  final AccessTokenSource _tokens;
  final Dio _dio;
  final bool _mp4Only;
  final AudioQuality Function() _quality;
  late final StreamPreparations _preparations;

  @override
  Future<Result<StreamSource, PlaybackFailure>> resolve(TrackId track) async {
    return switch (await _preparations.ready(track)) {
      Success() => switch (await _authorization()) {
        Success(value: final headers) => Success(
          StreamSource(uri: _streamUri(track), headers: headers),
        ),
        Err(:final failure) => Err(failure),
      },
      Err(:final failure) => Err(failure),
    };
  }

  @override
  bool isKept(TrackId track) => false;

  // L'échec, lui, dira pourquoi.
  @override
  bool canPlay(TrackId track) => true;

  @override
  void keepReady(List<TrackId> tracks) => _preparations.keep(tracks);

  Future<Result<void, PlaybackFailure>> _prepare(TrackId track) async {
    // Sans session valide, le routeur ramène déjà à la connexion.
    final Map<String, String> headers;
    switch (await _authorization()) {
      case Success(:final value):
        headers = value;
      case Err(:final failure):
        return Err(failure);
    }
    try {
      await _dio.headUri<void>(
        _streamUri(track),
        options: Options(headers: headers, receiveTimeout: preparationTimeout),
      );
      return const Success(null);
    } on DioException catch (error) {
      return Err(_failureOf(error));
    }
  }

  Future<Result<Map<String, String>, PlaybackFailure>> _authorization() async =>
      switch (await _tokens.accessToken()) {
        Success(value: final token) => Success({
          'Authorization': 'Bearer $token',
        }),
        // Jeton périmé, à renouveler sans réseau.
        Err(failure: SessionFailure.network) => const Err(
          PlaybackFailure.offline,
        ),
        Err() => const Err(PlaybackFailure.unexpected),
      };

  Uri _streamUri(TrackId track) => streamAddress(
    _dio.options.baseUrl,
    track.value,
    mp4Only: _mp4Only,
    quality: _quality(),
  );
}

AudioQuality _best() => AudioQuality.high;

PlaybackFailure _failureOf(DioException error) => switch (error.type) {
  DioExceptionType.connectionError ||
  DioExceptionType.connectionTimeout ||
  DioExceptionType.sendTimeout ||
  DioExceptionType.receiveTimeout => PlaybackFailure.offline,
  _ => switch (error.response?.statusCode) {
    404 => PlaybackFailure.unavailable,
    // Sans cet en-tête, le serveur est mal configuré. Une réponse à `HEAD` n'a
    // pas de corps où lire le code de l'erreur.
    503 when error.response?.headers.value('retry-after') != null =>
      PlaybackFailure.blocked,
    _ => PlaybackFailure.unexpected,
  },
};
