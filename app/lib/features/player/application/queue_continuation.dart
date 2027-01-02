import 'dart:async';

import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

/// Titres proches de [last], dans l'ordre de lecture ; `null` s'ils n'ont pas
/// pu être obtenus (pas de réseau).
typedef SimilarTracks = Future<List<QueuedTrack>?> Function(QueuedTrack last);

/// Enchaîne sur une radio quand la file est finie (US-QUEUE-05) : demandée
/// dès que le dernier titre commence, elle s'ajoute à la fin de la file, qui
/// continue sans blanc. Une file qui se répète n'a pas de fin.
final class QueueContinuation {
  new(this._session, {required this.similarTo, required this.enabled}) {
    _subscriptions = [
      _session.states.listen(_onState),
      _session.completions.listen((_) => _onCompleted()),
    ];
  }

  final PlaybackSession _session;
  final SimilarTracks similarTo;

  /// Réglage, relu à chaque fois.
  final bool Function() enabled;

  late final List<StreamSubscription<Object?>> _subscriptions;

  /// Dernier titre dont la radio a été demandée : une seule fois pendant
  /// qu'il joue, puis une autre à sa fin si elle n'est pas venue.
  QueueEntry? _asked;
  bool _waiting = false;

  /// Dernier titre fini avant que sa radio arrive : elle reprend la lecture.
  QueueEntry? _ended;
  PlaybackStatus _status = PlaybackStatus.idle;
  bool _disposed = false;

  void _onState(PlaybackState state) {
    final resumed = _status == PlaybackStatus.paused;
    _status = state.status;
    if (state.status != PlaybackStatus.playing) return;
    // Relancé par l'utilisateur : la radio ne doit plus l'interrompre.
    if (resumed) _ended = null;
    final last = _lastOf(state.queue);
    if (last == null || identical(last, _asked) || !enabled()) return;
    unawaited(_extend(last));
  }

  void _onCompleted() {
    final state = _session.state;
    // Un titre suivant se charge déjà.
    if (state.status == PlaybackStatus.loading) return;
    final last = _lastOf(state.queue);
    if (last == null || !enabled()) return;
    _ended = last;
    if (!_waiting || !identical(last, _asked)) unawaited(_extend(last));
  }

  Future<void> _extend(QueueEntry last) async {
    _asked = last;
    _waiting = true;
    final tracks = await similarTo(last.track);
    // Une demande plus récente l'a remplacée.
    if (_disposed || !identical(last, _asked)) return;
    _waiting = false;
    if (tracks == null) return;
    final queue = _session.state.queue;
    if (queue == null || !identical(_lastOf(queue), last) || !enabled()) {
      // La file a changé entre-temps : redemandée si ce titre redevient le
      // dernier.
      _asked = null;
      return;
    }
    final known = {for (final track in queue.tracks) track.id};
    final fresh = [
      for (final track in tracks)
        if (known.add(track.id)) track,
    ];
    if (fresh.isEmpty) return;
    _session.editQueue(
      (queue) => fresh.fold<PlaybackQueue>(queue, (q, t) => q.add(t)),
    );
    if (identical(_ended, last)) await _session.next();
  }

  /// Dernier titre de la file s'il est en cours et qu'elle ne se répète pas.
  static QueueEntry? _lastOf(PlaybackQueue? queue) =>
      queue != null &&
          queue.repeat == PlaybackRepeat.off &&
          queue.index == queue.entries.length - 1
      ? queue.entries.last
      : null;

  /// Cesse de suivre la lecture.
  Future<void> dispose() async {
    _disposed = true;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
  }
}
