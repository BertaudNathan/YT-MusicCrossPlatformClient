import 'dart:async';

import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/application/playback_state.dart';
import 'package:ytmusic_client/features/player/domain/audio_engine.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';

export 'package:ytmusic_client/features/player/application/playback_state.dart';

/// Session de lecture (US-PLAYER-01) : résout le flux du titre en cours, le
/// fait lire, enchaîne sur le suivant et passe les titres illisibles.
final class PlaybackSession {
  new(this._resolver, this._engine) {
    _subscriptions = [
      _engine.playing.listen(_onPlaying),
      _engine.position.listen((p) => _emit(_state.copyWith(position: p))),
      _engine.completed.listen((_) => unawaited(_onCompleted())),
      _engine.failures.listen((f) => unawaited(_fail(f))),
    ];
  }

  /// Au-delà, « précédent » revient au début du titre au lieu de changer.
  static const restartAfter = Duration(seconds: 3);

  final StreamResolver _resolver;
  final AudioEngine _engine;
  late final List<StreamSubscription<Object?>> _subscriptions;
  final _states = StreamController<PlaybackState>.broadcast(sync: true);
  final _events = StreamController<PlaybackEvent>.broadcast(sync: true);
  var _state = const PlaybackState();

  // Chaque ouverture de titre a son numéro : seule la dernière compte.
  int _request = 0;

  PlaybackState get state => _state;

  Stream<PlaybackState> get states => _states.stream;

  Stream<PlaybackEvent> get events => _events.stream;

  /// Lit [queue] depuis son titre en cours.
  Future<void> start(PlaybackQueue queue) => _open(queue);

  /// Met en pause ou reprend.
  Future<void> toggle() async {
    switch (_state.status) {
      case PlaybackStatus.playing:
        await _engine.pause();
      case PlaybackStatus.paused:
        await _engine.play();
      case PlaybackStatus.idle || PlaybackStatus.loading:
        return;
    }
  }

  Future<void> seek(Duration position) => _engine.seek(position);

  /// Avance (ou recule si [offset] est négatif) dans le titre en cours, sans
  /// sortir du titre.
  Future<void> seekBy(Duration offset) async {
    if (_state.track == null) return;
    var target = _state.position + offset;
    final duration = _state.duration;
    if (duration != null && target > duration) target = duration;
    if (target < Duration.zero) target = Duration.zero;
    await _engine.seek(target);
  }

  /// Titre suivant, s'il y en a un.
  Future<void> next() async {
    final next = _state.queue?.next();
    if (next != null) await _open(next);
  }

  /// Titre précédent, ou début du titre en cours passé ses premières
  /// secondes (ou au premier titre).
  Future<void> previous() async {
    final previous = _state.queue?.previous();
    if (previous == null || _state.position > restartAfter) {
      await _engine.seek(Duration.zero);
      return;
    }
    await _open(previous);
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

  Future<void> _open(PlaybackQueue queue) async {
    final request = ++_request;
    final track = queue.current;
    _emit(
      PlaybackState(
        queue: queue,
        status: PlaybackStatus.loading,
        duration: track.duration,
      ),
    );
    final loaded = await _load(queue);
    if (request != _request) return;
    switch (loaded) {
      case Success(:final value):
        // Le moteur ne redit pas « en lecture » d'un titre au suivant : la
        // session l'annonce elle-même ; pauses et reprises viennent du moteur.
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

  /// Le titre en cours est illisible : le signaler et passer au suivant.
  Future<void> _fail(PlaybackFailure failure) async {
    final queue = _state.queue;
    if (queue == null) return;
    _events.add(TrackFailed(queue.current, failure));
    // Sans lecture sur la plateforme, les titres suivants échoueraient aussi ;
    // après le dernier, on ne recommence pas : tous pourraient échouer.
    final last = queue.index == queue.entries.length - 1;
    final next = failure == PlaybackFailure.unsupported || last
        ? null
        : queue.next();
    if (next != null) {
      await _open(next);
      return;
    }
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
    final next = _state.queue?.next();
    if (next != null) {
      await _open(next);
      return;
    }
    _emit(_state.copyWith(status: PlaybackStatus.paused));
  }

  void _onPlaying(bool playing) {
    if (_state.status == PlaybackStatus.loading) return;
    if (_state.queue == null) return;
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
