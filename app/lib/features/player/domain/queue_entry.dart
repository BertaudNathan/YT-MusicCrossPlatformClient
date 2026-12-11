import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

/// Une place de la file : un même titre peut y figurer plusieurs fois, chaque
/// place a sa clé.
@immutable
final class QueueEntry {
  const new({required this.key, required this.track});

  /// Clé unique dans la file, stable quand la file change d'ordre.
  final int key;

  final QueuedTrack track;
}

/// Répétition de la lecture.
enum PlaybackRepeat {
  /// La lecture s'arrête après le dernier titre.
  off,

  /// La file recommence au premier titre après le dernier.
  all,

  /// Le titre en cours recommence quand il se termine.
  one,
}
