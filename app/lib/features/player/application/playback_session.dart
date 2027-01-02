import 'dart:async';

import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/application/playable_tracks.dart';
import 'package:ytmusic_client/features/player/application/playback_state.dart';
import 'package:ytmusic_client/features/player/domain/audio_engine.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';

export 'package:ytmusic_client/features/player/application/playback_state.dart';
export 'package:ytmusic_client/features/player/application/track_navigation.dart';

/// Session de lecture (US-PLAYER-01) : résout le flux du titre en cours, le
/// fait lire, enchaîne sur le suivant et passe les titres illisibles.
final class PlaybackSession {
  new(this._resolver, this._engine) {
    _subscriptions = [
      _engine.playing.listen(_onPlaying),
      _engine.position.listen((p) => _emit(_state.copyWith(position: p))),
      _engine.completed.listen((_) => unawaited(_onCompleted())),
      _engine.failures.listen(_onBroken),
    ];
  }

  final StreamResolver _resolver;
  final AudioEngine _engine;
  late final List<StreamSubscription<Object?>> _subscriptions;
  final _states = StreamController<PlaybackState>.broadcast(sync: true);
  final _events = StreamController<PlaybackEvent>.broadcast(sync: true);
  var _state = const PlaybackState();

  // Chaque ouverture de titre a son numéro : seule la dernière compte.
  int _request = 0;

  // Position où reprendre le titre restauré, pas encore chargé.
  Duration? _resumeAt;

  // Un message par suite de titres illisibles ; un blocage se dit toujours.
  bool _told = false;

  PlaybackState get state => _state;

  Stream<PlaybackState> get states => _states.stream;

  Stream<PlaybackEvent> get events => _events.stream;

  /// Signalé quand un titre est lu jusqu'au bout, même s'il se répète.
  Stream<void> get completions => _engine.completed;

  /// File au titre suivant à lire, ou `null` à la fin.
  PlaybackQueue? get nextQueue => _resolver.nextIn(_state.queue);

  /// File au titre précédent à lire, ou `null` au début.
  PlaybackQueue? get previousQueue => _resolver.previousIn(_state.queue);

  /// Lit [queue] depuis son titre en cours.
  Future<void> start(PlaybackQueue queue) => _open(queue);

  /// Remet la file et la position d'avant la relance (US-PLAYER-06), en
  /// pause : rien n'est chargé avant que l'utilisateur lance la lecture.
  /// Sans effet si une file est déjà là.
  void restore(ResumePoint point) {
    if (_state.queue != null) return;
    _resumeAt = point.position;
    _emit(PlaybackState.restored(point));
  }

  /// Met en pause ou reprend.
  Future<void> toggle() async {
    final queue = _state.queue;
    final resumeAt = _resumeAt;
    if (queue != null && resumeAt != null) {
      await _open(queue, from: resumeAt);
      return;
    }
    switch (_state.status) {
      case PlaybackStatus.playing:
        await _engine.pause();
      case PlaybackStatus.paused:
        await _engine.play();
      case PlaybackStatus.idle || PlaybackStatus.loading:
        return;
    }
  }

  /// Se place à [position] ; avant le chargement d'un titre restauré, change
  /// seulement l'endroit où il reprendra.
  Future<void> seek(Duration position) {
    if (_resumeAt == null) return _engine.seek(position);
    _resumeAt = position;
    _emit(_state.copyWith(position: position));
    return Future.value();
  }

  /// Lit le titre [position] de la file.
  Future<void> jumpTo(int position) async {
    final queue = _state.queue?.jumpTo(position);
    if (queue != null) await _open(queue);
  }

  /// Change la file sans interrompre le titre en cours ; [change] rend `null`
  /// si le changement est impossible.
  void editQueue(PlaybackQueue? Function(PlaybackQueue queue) change) {
    final queue = _state.queue;
    final changed = queue == null ? null : change(queue);
    if (changed == null) return;
    _emit(_state.copyWith(queue: changed));
    _resolver.keepReady(changed.readyWindow());
  }

  /// Arrête la lecture et libère le moteur.
  Future<void> close() async {
    _request++;
    // Le moteur d'abord : la fermeture des flux attend leurs auditeurs.
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    await _engine.dispose();
    unawaited(_states.close());
    unawaited(_events.close());
  }

  Future<void> _open(
    PlaybackQueue queue, {
    Duration from = .zero,
    bool skipping = false,
  }) async {
    final request = ++_request;
    _told = _told && skipping;
    _resumeAt = null;
    final track = queue.current;
    _emit(PlaybackState.loading(queue, from: from));
    final loaded = await _load(queue);
    if (request != _request) return;
    switch (loaded) {
      case Success(:final value):
        // Le moteur ne redit pas « en lecture » d'un titre au suivant : la
        // session l'annonce elle-même ; pauses et reprises viennent du moteur.
        if (from > Duration.zero) await _engine.seek(from);
        _emit(_state.copyWith(status: PlaybackStatus.playing, duration: value));
        await _engine.play();
        _events.add(TrackStarted(track));
      case Err(:final failure):
        await _fail(failure);
    }
  }

  Future<Result<Duration?, PlaybackFailure>> _load(PlaybackQueue queue) async {
    final request = _request;
    _resolver.keepReady(queue.readyWindow());
    final stream = await _resolver.resolve(queue.current.id);
    if (request != _request) return const Success(null);
    return switch (stream) {
      Success(value: final source) => await _engine.load(source),
      Err(:final failure) => Err(failure),
    };
  }

  /// Flux coupé pendant la lecture. Pendant un chargement, le moteur annonce
  /// aussi l'échec que [AudioEngine.load] rend déjà : le compter deux fois
  /// sauterait un titre.
  void _onBroken(PlaybackFailure failure) {
    final track = _state.track;
    if (track == null || _state.status == PlaybackStatus.loading) return;
    final reachable = _resolver.canPlay(track.id);
    unawaited(_fail(reachable ? failure : PlaybackFailure.offline));
  }

  /// Le titre en cours est illisible : le signaler et passer au suivant ;
  /// hors connexion, au suivant gardé sur l'appareil.
  Future<void> _fail(PlaybackFailure failure) async {
    final queue = _state.queue;
    if (queue == null) return;
    final told = _told && failure != PlaybackFailure.blocked;
    if (!told) _events.add(TrackFailed(queue.current, failure));
    _told = true;
    final next = _resolver.replacementIn(queue, failure);
    if (next != null) return await _open(next, skipping: true);
    _request++;
    await _engine.stop();
    _emit(_state.copyWith(status: PlaybackStatus.paused));
  }

  Future<void> _onCompleted() async {
    if (_state.queue?.repeat == PlaybackRepeat.one) {
      await _engine.seek(Duration.zero);
      await _engine.play();
      return;
    }
    final next = nextQueue;
    if (next != null) return await _open(next);
    // Le moteur se dit encore « en lecture » : sans pause, « Lire » serait
    // sans effet et un déplacement relancerait le son.
    final request = _request;
    await _engine.pause();
    if (request == _request) await _engine.seek(Duration.zero);
  }

  void _onPlaying(bool playing) {
    if (_state.status == PlaybackStatus.loading || _state.queue == null) return;
    _emit(
      _state.copyWith(
        status: playing ? PlaybackStatus.playing : PlaybackStatus.paused,
      ),
    );
  }

  void _emit(PlaybackState state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }
}
