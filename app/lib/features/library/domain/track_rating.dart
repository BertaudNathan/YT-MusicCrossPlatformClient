import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';

/// Genre de modification de la file d'envoi : aimer un titre ou ne plus
/// l'aimer.
const trackRatingOperation = 'track.rating';

/// Titre aimé, ou plus aimé, sur l'appareil (US-LIBRARY-02).
@immutable
final class TrackRating {
  const new({required this.track, required this.liked});

  /// Le titre, avec ce que la bibliothèque en affiche.
  final LikedTrack track;
  final bool liked;
}

/// Titres aimés à envoyer au compte : appliqués tout de suite sur l'appareil
/// et gardés jusqu'à leur envoi, même hors-ligne.
abstract interface class TrackRatings {
  /// Applique [ratings] dans l'ordre à la bibliothèque gardée et les met en
  /// file d'envoi.
  Future<void> rateAll(List<TrackRating> ratings);

  /// Notes pas encore envoyées, dans l'ordre.
  Future<List<TrackRating>> pending();

  /// [pending], puis à chaque changement.
  Stream<List<TrackRating>> watchPending();
}

/// Bibliothèque avec des titres aimés ou plus aimés depuis sa
/// synchronisation.
extension RatedLibrary on Library {
  /// Applique [ratings] dans l'ordre : un titre aimé passe en tête, un titre
  /// plus aimé disparaît.
  Library rated(Iterable<TrackRating> ratings) {
    final liked = [...likedTracks];
    for (final rating in ratings) {
      liked.removeWhere((track) => track.id == rating.track.id);
      if (rating.liked) liked.insert(0, rating.track);
    }
    return Library(
      syncedAt: syncedAt,
      playlists: playlists,
      likedTracks: liked,
    );
  }
}
