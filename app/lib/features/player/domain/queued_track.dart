import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Titre de la file de lecture, avec ce que le lecteur affiche.
@immutable
final class QueuedTrack {
  const new({
    required this.id,
    required this.title,
    required this.artists,
    this.artwork,
    this.duration,
  });

  final TrackId id;
  final String title;
  final List<String> artists;

  /// Pochette déjà validée (hôte Google, HTTPS).
  final Uri? artwork;

  /// Durée annoncée par le catalogue ; le flux donne la durée exacte.
  final Duration? duration;
}
