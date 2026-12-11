import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

/// Avancement du titre en cours.
enum PlaybackStatus { idle, loading, playing, paused }

/// Ce que le lecteur montre : la file, le titre en cours et sa position.
@immutable
final class PlaybackState {
  const new({
    this.queue,
    this.status = PlaybackStatus.idle,
    this.position = Duration.zero,
    this.duration,
  });

  final PlaybackQueue? queue;
  final PlaybackStatus status;
  final Duration position;

  /// Durée du titre en cours, si elle est connue.
  final Duration? duration;

  QueuedTrack? get track => queue?.current;

  PlaybackState copyWith({
    PlaybackQueue? queue,
    PlaybackStatus? status,
    Duration? position,
    Duration? duration,
  }) => PlaybackState(
    queue: queue ?? this.queue,
    status: status ?? this.status,
    position: position ?? this.position,
    duration: duration ?? this.duration,
  );
}

/// Changement à annoncer (lecteur d'écran, message).
@immutable
sealed class PlaybackEvent {
  const new(this.track);

  final QueuedTrack track;
}

/// Un titre commence.
final class TrackStarted extends PlaybackEvent {
  const new(super.track);
}

/// Un titre n'a pas pu être lu ; le lecteur passe au suivant.
final class TrackFailed extends PlaybackEvent {
  const new(super.track, this.failure);

  final PlaybackFailure failure;
}
