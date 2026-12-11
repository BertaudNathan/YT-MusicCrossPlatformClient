import 'dart:async';

import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Préparation d'un titre par le serveur (`HEAD /v1/streams`, ADR 0011).
typedef Preparation = Future<Result<void, PlaybackFailure>> Function(
  TrackId track,
);

/// Préparations des titres de la file, faites d'avance.
///
/// Une préparation en cours est partagée : changer de titre ne la relance
/// pas, elle se termine et sert dès qu'on y revient. Quelques-unes à la fois
/// seulement, dans l'ordre de priorité ; le titre demandé passe devant.
final class StreamPreparations {
  new(
    this._prepare, {
    required this._clock,
    this.parallel = 3,
    this.freshness = const Duration(minutes: 30),
  });

  final Preparation _prepare;
  final Clock _clock;

  /// Préparations lancées en même temps, au plus, pour la file.
  final int parallel;

  /// Au-delà, le serveur a pu oublier la résolution : on la refait.
  final Duration freshness;

  final _entries = <TrackId, _Entry>{};
  var _kept = <TrackId>[];
  var _running = 0;

  /// Préparation de [track] : celle en cours ou réussie récemment, sinon une
  /// nouvelle, lancée tout de suite.
  Future<Result<void, PlaybackFailure>> ready(TrackId track) {
    final entry = _entries[track];
    if (entry != null && (entry.running || _isFresh(entry))) {
      return entry.outcome;
    }
    return _start(track).outcome;
  }

  /// Garde prêts [tracks], par priorité, et oublie les autres ; une
  /// préparation en cours se termine quand même.
  void keep(List<TrackId> tracks) {
    _kept = List.of(tracks);
    _entries.removeWhere((id, entry) => !entry.running && !_kept.contains(id));
    _pump();
  }

  void _pump() {
    for (final track in _kept) {
      if (_running >= parallel) return;
      final entry = _entries[track];
      // Un échec n'est retenté que si le titre est demandé.
      if (entry == null || (entry.succeeded && !_isFresh(entry))) {
        _start(track);
      }
    }
  }

  _Entry _start(TrackId track) {
    _running++;
    final entry = _Entry(_prepare(track));
    _entries[track] = entry;
    unawaited(entry.outcome.then((outcome) => _finish(track, entry, outcome)));
    return entry;
  }

  void _finish(
    TrackId track,
    _Entry entry,
    Result<void, PlaybackFailure> outcome,
  ) {
    _running--;
    entry
      ..running = false
      ..succeeded = outcome is Success
      ..finishedAt = _clock.now();
    if (!_kept.contains(track) && identical(_entries[track], entry)) {
      _entries.remove(track);
    }
    _pump();
  }

  bool _isFresh(_Entry entry) => switch (entry.finishedAt) {
    final at? when entry.succeeded => _clock.now().difference(at) < freshness,
    _ => false,
  };
}

final class _Entry {
  new(this.outcome);

  final Future<Result<void, PlaybackFailure>> outcome;
  bool running = true;
  bool succeeded = false;
  DateTime? finishedAt;
}
