import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';

/// Où trouver les paroles d'un titre (US-LYRICS-01).
abstract interface class LyricsSource {
  /// Paroles de [track], au moins une ligne ; [LyricsFailure.none] s'il n'y
  /// en a pas. Seule la mention de la source suit [languageCode].
  Future<Result<Lyrics, LyricsFailure>> of(
    LyricsTrackId track, {
    required String languageCode,
  });
}
