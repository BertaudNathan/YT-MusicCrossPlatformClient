import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Déplacements dans la file qui passent les titres hors d'atteinte
/// (US-OFFLINE-02).
extension QueueSkips on PlaybackQueue {
  /// Comme [next], en sautant les titres que [canPlay] refuse ; sans [wrap],
  /// ne recommence pas la file même si elle se répète.
  PlaybackQueue? nextWhere(
    bool Function(TrackId track) canPlay, {
    bool wrap = true,
  }) => _firstWhere(canPlay, (queue) {
    final last = queue.index == entries.length - 1;
    return last && !wrap ? null : queue.next();
  });

  /// Comme [previous], en sautant les titres que [canPlay] refuse.
  PlaybackQueue? previousWhere(bool Function(TrackId track) canPlay) =>
      _firstWhere(canPlay, (queue) => queue.previous());

  PlaybackQueue? _firstWhere(
    bool Function(TrackId track) canPlay,
    PlaybackQueue? Function(PlaybackQueue queue) step,
  ) {
    var queue = step(this);
    // Un tour au plus : la file peut se répéter.
    for (var i = 0; i < entries.length && queue != null; i++) {
      if (canPlay(queue.current.id)) return queue;
      queue = step(queue);
    }
    return null;
  }
}
