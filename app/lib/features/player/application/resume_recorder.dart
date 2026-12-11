import 'dart:async';

import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';

/// Enregistre où reprendre la lecture (US-PLAYER-06) : à chaque changement
/// de titre, de file ou d'état, et toutes les [every] d'écoute entre deux.
final class ResumeRecorder {
  new(PlaybackSession session, this._store) {
    _subscription = session.states.listen(_onState);
  }

  /// Écart de position qui déclenche un nouvel enregistrement : une app
  /// tuée en pleine lecture reprend au plus ce temps en arrière.
  static const every = Duration(seconds: 10);

  final ResumeStore _store;
  late final StreamSubscription<PlaybackState> _subscription;
  PlaybackQueue? _queue;
  PlaybackStatus? _status;
  Duration _position = Duration.zero;

  Future<void> dispose() => _subscription.cancel();

  void _onState(PlaybackState state) {
    final queue = state.queue;
    if (queue == null || state.status == PlaybackStatus.loading) return;
    final changed =
        !identical(queue, _queue) ||
        state.status != _status ||
        (state.position - _position).abs() >= every;
    if (!changed) return;
    _queue = queue;
    _status = state.status;
    _position = state.position;
    unawaited(_store.save(ResumePoint(queue: queue, position: state.position)));
  }
}
