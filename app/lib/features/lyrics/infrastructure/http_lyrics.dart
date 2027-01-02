import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_source.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';

/// Paroles par `GET /v1/tracks/{videoId}/lyrics`, avec le client HTTP
/// authentifié.
final class HttpLyrics implements LyricsSource {
  const new(this._dio);

  final Dio _dio;

  @override
  Future<Result<Lyrics, LyricsFailure>> of(
    LyricsTrackId track, {
    required String languageCode,
  }) async {
    try {
      // Identifiant validé (LyricsTrackId) : chemin sans injection.
      final response = await _dio.get<Object?>(
        '/v1/tracks/${track.value}/lyrics',
        options: Options(headers: {'Accept-Language': languageCode}),
      );
      final lyrics = _lyricsFrom(response.data);
      return lyrics == null
          ? const Err(LyricsFailure.unexpected)
          : Success(lyrics);
    } on DioException catch (error) {
      return Err(_failureOf(error));
    }
  }
}

/// `Lyrics` du contrat (docs/api/openapi.json) ; `null` s'il n'est pas
/// respecté.
Lyrics? _lyricsFrom(Object? body) {
  if (body
      case {'lines': final List<Object?> raw, 'source': final String? source}
      when raw.isNotEmpty) {
    final lines = [
      for (final line in raw)
        if (line case {'text': final String text}) text,
    ];
    if (lines.length == raw.length) return Lyrics(lines: lines, source: source);
  }
  return null;
}

/// Selon docs/api/erreurs.md.
LyricsFailure _failureOf(DioException error) {
  if (error.error is Failure) return LyricsFailure.signedOut;
  return switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => LyricsFailure.offline,
    _ => switch (error.response?.statusCode) {
      401 => LyricsFailure.signedOut,
      404 => LyricsFailure.none,
      502 || 503 => LyricsFailure.unavailable,
      _ => LyricsFailure.unexpected,
    },
  };
}
