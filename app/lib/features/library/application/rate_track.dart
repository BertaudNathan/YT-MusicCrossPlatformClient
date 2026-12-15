import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';

/// Aime un titre, ou ne l'aime plus (US-LIBRARY-02) : appliqué tout de suite
/// sur l'appareil, même hors-ligne, puis envoyé au compte.
final class RateTrack {
  const new(this._ratings);

  final TrackRatings _ratings;

  Future<void> call(LikedTrack track, {required bool liked}) =>
      _ratings.rate(TrackRating(track: track, liked: liked));
}
