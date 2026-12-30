import 'dart:async';

import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';

/// Enregistre ce qui est écouté (US-STATS-02), sans jamais gêner la lecture.
///
/// Le temps entendu entre deux positions est la plus petite de deux durées :
/// l'avance dans le titre et le temps passé. Un saut avance sans que le temps
/// passe ; une attente du réseau laisse passer le temps sans avancer ; en
/// arrière-plan, les positions s'espacent mais les deux avancent ensemble.
final class ListeningRecorder {
  new(
    PlaybackSession session,
    this._store, {
    required this._clock,
    required this._elapsed,
    required this._utcOffsetOf,
    required this._newId,
  }) {
    _subscriptions = [
      session.states.listen(_onState),
      // Un titre répété recommence sans être rechargé : autre écoute.
      session.completions.listen((_) => _finish()),
    ];
  }

  /// Temps entendu entre deux enregistrements : une app tuée en pleine
  /// lecture perd au plus ce temps.
  static const every = Duration(seconds: 10);

  /// Un titre passé aussitôt n'est pas une écoute.
  static const least = Duration(seconds: 1);

  final ListeningStore _store;
  final Clock _clock;

  /// Temps qui passe, insensible aux changements d'heure.
  final Duration Function() _elapsed;
  final Duration Function(DateTime utc) _utcOffsetOf;
  final String Function() _newId;
  late final List<StreamSubscription<Object?>> _subscriptions;

  _Listen? _current;
  bool _wasPlaying = false;
  Duration _position = Duration.zero;
  Duration _at = Duration.zero;

  /// Enregistre l'écoute en cours et cesse de suivre la session.
  Future<void> dispose() async {
    _finish();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
  }

  /// Oublie l'écoute en cours si [scope] la couvre : elle n'est plus
  /// enregistrée, même si le titre continue. La suivante l'est de nouveau.
  void forget(ListeningScope scope) {
    final listen = _current;
    if (listen != null && scope.covers(listen.toEvent())) {
      listen.forgotten = true;
    }
  }

  void _onState(PlaybackState state) {
    final heard = _heardUntil(state);
    final track = state.track;
    if (state.status == PlaybackStatus.loading || track == null) {
      _finish();
      return;
    }
    if (heard > Duration.zero) _add(heard, track, state.duration);
    if (!_wasPlaying) _save();
  }

  /// Temps entendu depuis l'état précédent.
  Duration _heardUntil(PlaybackState state) {
    final now = _elapsed();
    final passed = now - _at;
    final advanced = state.position - _position;
    final wasPlaying = _wasPlaying;
    _at = now;
    _position = state.position;
    _wasPlaying = state.status == PlaybackStatus.playing;
    if (!wasPlaying || advanced <= Duration.zero) return Duration.zero;
    return advanced < passed ? advanced : passed;
  }

  void _add(Duration heard, QueuedTrack track, Duration? duration) {
    final listen = _current ??= _begin(track, heard);
    if (listen == null) return;
    listen
      ..heard += heard
      ..duration = duration ?? track.duration;
    if (listen.heard - listen.saved >= every) _save();
  }

  _Listen? _begin(QueuedTrack track, Duration heard) {
    final id = ListeningEventId.create(_newId()).fold((id) => id, (_) => null);
    final trackId = ListenedTrackId.create(track.id.value)
        .fold((id) => id, (_) => null);
    if (id == null || trackId == null) return null;
    final startedAt = _clock.now().subtract(heard);
    return _Listen(
      id,
      ListenedTrack(
        id: trackId,
        title: track.title,
        artists: [
          for (final artist in track.artists)
            Credit(artist.name, pageId: artist.pageId),
        ],
      ),
      startedAt,
      _utcOffsetOf(startedAt),
    );
  }

  void _finish() {
    _save();
    _current = null;
  }

  void _save() {
    final listen = _current;
    if (listen == null || listen.forgotten || listen.heard < least) return;
    if (listen.heard == listen.saved) return;
    listen.saved = listen.heard;
    // Base fermée ou disque plein : l'écoute est perdue, la lecture continue.
    unawaited(_store.save(listen.toEvent()).onError((_, _) {}));
  }
}

/// Écoute en cours.
final class _Listen {
  new(this.id, this.track, this.startedAt, this.utcOffset);

  final ListeningEventId id;
  final ListenedTrack track;
  final DateTime startedAt;
  final Duration utcOffset;
  Duration? duration;
  Duration heard = Duration.zero;
  Duration saved = Duration.zero;
  bool forgotten = false;

  ListeningEvent toEvent() => ListeningEvent(
    id: id,
    track: track,
    startedAt: startedAt,
    utcOffset: utcOffset,
    listened: heard,
    qualified: isQualifiedPlay(heard, duration: duration),
  );
}
