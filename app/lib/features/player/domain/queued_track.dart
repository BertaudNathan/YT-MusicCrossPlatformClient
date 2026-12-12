import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Titre de la file de lecture, avec ce que le lecteur affiche.
@immutable
final class QueuedTrack {
  const new({
    required this.id,
    required this.title,
    required this.artists,
    this.album,
    this.artwork,
    this.duration,
  });

  final TrackId id;
  final String title;

  /// Artistes crédités, chacun avec sa page quand il en a une.
  final List<Credit> artists;

  /// Album du titre, s'il est connu.
  final Credit? album;

  /// Pochette déjà validée (hôte Google, HTTPS).
  final Uri? artwork;

  /// Durée annoncée par le catalogue ; le flux donne la durée exacte.
  final Duration? duration;
}
