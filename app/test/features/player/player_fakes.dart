import 'dart:async';

import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/audio_engine.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/system_media_controls.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

/// Titre de test : identifiant à 11 caractères tiré de [name].
QueuedTrack trackOf(String name, {Duration? duration}) => QueuedTrack(
  id: TrackId.create(name.padRight(11, '_').substring(0, 11))
      .fold((id) => id, (f) => throw StateError(f.code)),
  title: name,
  artists: const [Credit('Daft Punk')],
  duration: duration,
);

/// Moteur audio simulé : le test pousse lui-même les événements.
final class FakeEngine implements AudioEngine {
  final playingChanges = StreamController<bool>.broadcast(sync: true);
  final positionChanges = StreamController<Duration>.broadcast(sync: true);
  final completions = StreamController<void>.broadcast(sync: true);
  final failureEvents = StreamController<PlaybackFailure>.broadcast(sync: true);

  final loaded = <Uri>[];
  final loadedLocal = <LocalAudio>[];
  final loadedHeaders = <Map<String, String>>[];
  final calls = <String>[];
  Result<Duration?, PlaybackFailure> loadOutcome = const Success(
    Duration(minutes: 5),
  );

  @override
  Stream<bool> get playing => playingChanges.stream;

  @override
  Stream<Duration> get position => positionChanges.stream;

  @override
  Stream<void> get completed => completions.stream;

  @override
  Stream<PlaybackFailure> get failures => failureEvents.stream;

  @override
  Future<Result<Duration?, PlaybackFailure>> load(PlayableAudio source) async {
    switch (source) {
      case StreamSource(:final uri, :final headers):
        loaded.add(uri);
        loadedHeaders.add(headers);
      case LocalAudio():
        loadedLocal.add(source);
    }
    return loadOutcome;
  }

  // Comme `just_audio`, l'état « en lecture » n'est annoncé que s'il change :
  // il reste vrai d'un titre au suivant.
  bool isPlaying = false;

  void _setPlaying(bool playing) {
    if (playing == isPlaying) return;
    isPlaying = playing;
    playingChanges.add(playing);
  }

  @override
  Future<void> play() async {
    calls.add('play');
    _setPlaying(true);
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    _setPlaying(false);
  }

  @override
  Future<void> seek(Duration position) async {
    calls.add('seek ${position.inSeconds}');
    positionChanges.add(position);
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    _setPlaying(false);
  }

  @override
  Future<void> dispose() async => calls.add('dispose');
}

/// Résolveur simulé : une adresse par titre, ou l'échec prévu pour lui.
final class FakeResolver implements StreamResolver {
  final failing = <String, PlaybackFailure>{};
  final asked = <String>[];
  final kept = <List<TrackId>>[];

  /// Titres hors d'atteinte sans réseau.
  final unreachable = <String>{};

  /// Titres gardés sur l'appareil.
  final onDevice = <String>{};

  @override
  bool isKept(TrackId track) => onDevice.contains(track.value);

  @override
  bool canPlay(TrackId track) =>
      isKept(track) || !unreachable.contains(track.value);

  @override
  void keepReady(List<TrackId> tracks) => kept.add(tracks);

  @override
  Future<Result<StreamSource, PlaybackFailure>> resolve(TrackId track) async {
    asked.add(track.value);
    final failure = failing[track.value];
    if (failure != null) return Err(failure);
    return Success(
      StreamSource(
        uri: Uri.parse('https://media.test/${track.value}'),
        headers: const {'Authorization': 'Bearer ya29.access'},
      ),
    );
  }
}

/// Contrôles du système simulés : ce qu'ils montrent, et les commandes que
/// le test y envoie.
final class FakeSystemControls implements SystemMediaControls {
  final shown = <NowPlaying>[];
  int cleared = 0;
  final _commands = StreamController<MediaCommand>.broadcast(sync: true);

  void press(MediaCommand command) => _commands.add(command);

  NowPlaying get last => shown.last;

  @override
  Stream<MediaCommand> get commands => _commands.stream;

  @override
  void show(NowPlaying nowPlaying) => shown.add(nowPlaying);

  @override
  void clear() => cleared++;
}
