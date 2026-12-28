import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/audio_engine.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/infrastructure/local_audio_source.dart';

/// Moteur audio `just_audio` (ADR 0011) ; `just_audio_media_kit` le prend en
/// charge sous Windows et Linux.
final class JustAudioEngine implements AudioEngine {
  const new(this._player);

  final AudioPlayer _player;

  @override
  Stream<bool> get playing => _player.playingStream;

  @override
  Stream<Duration> get position => _player.positionStream;

  @override
  Stream<void> get completed => _player.processingStateStream.where(
    (state) => state == ProcessingState.completed,
  );

  // Le code d'erreur dépend de la plateforme : pas de distinction fiable
  // entre réseau perdu et flux illisible.
  @override
  Stream<PlaybackFailure> get failures =>
      _player.errorStream.map((_) => PlaybackFailure.unexpected);

  @override
  Future<Result<Duration?, PlaybackFailure>> load(PlayableAudio source) async {
    try {
      return Success(await switch (source) {
        StreamSource(:final uri, :final headers) => _player.setUrl(
          '$uri',
          headers: headers,
        ),
        LocalAudio() => _player.setAudioSource(LocalAudioSource(source)),
      });
    } on PlayerInterruptedException {
      // Un autre titre a été demandé entre-temps : la session l'ignore.
      return const Success(null);
    } on PlayerException {
      return const Err(PlaybackFailure.unexpected);
    }
  }

  /// `just_audio` termine ce futur à la pause : on ne l'attend pas.
  @override
  Future<void> play() async => unawaited(_player.play().onError((_, _) {}));

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
