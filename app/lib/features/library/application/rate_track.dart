import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';

/// Aime des titres, ou ne les aime plus (US-LIBRARY-02) :
/// appliqué tout de suite
/// sur l'appareil, même hors-ligne, puis envoyé au compte.
final class RateTracks {
  const new(this._ratings);

  final TrackRatings _ratings;

  Future<void> call(List<LikedTrack> tracks, {required bool liked}) =>
      _ratings.rateAll([
        for (final track in tracks) TrackRating(track: track, liked: liked),
      ]);
}
