import 'dart:async';

import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/application/queue_actions.dart';
import 'package:ytmusic_client/features/player/domain/system_media_controls.dart';

/// Relie la session aux contrôles du système (US-PLAYER-02) : ils montrent
/// le titre en cours et pilotent la lecture, app en arrière-plan comprise.
final class SystemControlsLink {
  new(this._session, this._controls) {
    _subscriptions = [
      _session.states.listen(_onState),
      _controls.commands.listen((command) => unawaited(_onCommand(command))),
    ];
    _onState(_session.state);
  }

  /// Au-delà d'un tel écart entre deux positions reçues, la lecture a sauté
  /// (déplacement dans le titre) : le système doit l'apprendre. Sinon il
  /// fait avancer la position seul.
  static const jump = Duration(seconds: 2);

  final PlaybackSession _session;
  final SystemMediaControls _controls;
  late final List<StreamSubscription<Object?>> _subscriptions;
  NowPlaying? _shown;
  Duration _lastPosition = Duration.zero;

  /// Retire les contrôles et cesse de suivre la session.
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _controls.clear();
  }

  void _onState(PlaybackState state) {
    final track = state.track;
    final jumped = (state.position - _lastPosition).abs() > jump;
    _lastPosition = state.position;
    if (track == null) return;
    final next = NowPlaying(
      track: track,
      playing: state.status == PlaybackStatus.playing,
      loading: state.status == PlaybackStatus.loading,
      position: state.position,
      duration: state.duration,
      hasNext: state.queue?.hasNext ?? false,
      shuffled: state.queue?.shuffled ?? false,
    );
    if (!jumped && (_shown?.looksLike(next) ?? false)) return;
    _shown = next;
    _controls.show(next);
  }

  Future<void> _onCommand(MediaCommand command) => switch (command) {
    PlayCommand() => _setPlaying(true),
    PauseCommand() || StopCommand() => _setPlaying(false),
    NextCommand() => _session.next(),
    PreviousCommand() => _session.previous(),
    SeekCommand(:final position) => _session.seek(position),
    ShuffleCommand() => Future.sync(_session.toggleShuffle),
    // Les « J'aime » viendront avec la bibliothèque : le bouton est déjà là.
    LikeCommand() => Future<void>.value(),
  };

  Future<void> _setPlaying(bool playing) async {
    final status = _session.state.status;
    final isPlaying = status == PlaybackStatus.playing;
    if (status == PlaybackStatus.paused && playing || isPlaying && !playing) {
      await _session.toggle();
    }
  }
}
