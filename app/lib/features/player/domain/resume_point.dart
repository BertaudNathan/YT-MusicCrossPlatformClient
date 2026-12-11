import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';

/// Où reprendre la lecture au relancement (US-PLAYER-06) : la file, le titre
/// en cours et la position dans ce titre.
@immutable
final class ResumePoint {
  const new({required this.queue, required this.position});

  final PlaybackQueue queue;

  /// Position dans le titre en cours.
  final Duration position;
}

/// Garde le point de reprise du compte : un seul, remplacé à chaque fois.
abstract interface class ResumeStore {
  /// Dernier point enregistré, ou `null` s'il n'y en a pas (ou s'il est
  /// illisible).
  Future<ResumePoint?> load();

  Future<void> save(ResumePoint point);
}
