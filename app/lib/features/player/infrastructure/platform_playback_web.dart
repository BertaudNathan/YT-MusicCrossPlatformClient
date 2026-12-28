import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/audio_engine.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_opener.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/system_media_controls.dart';
import 'package:ytmusic_client/features/player/infrastructure/audio_service_controls.dart';
import 'package:ytmusic_client/features/player/infrastructure/no_system_media_controls.dart';
import 'package:ytmusic_client/features/player/infrastructure/unsupported_stream_resolver.dart';

/// Rien à préparer sur le web.
void preparePlayback() {}

/// Pas de contrôles du système sur le web : rien n'y est lu.
Future<SystemMediaControls> openSystemControls(
  SystemControlTexts texts,
) async => const NoSystemMediaControls();

/// Pas de lecture sur le web (ADR 0011) : l'élément audio du navigateur ne
/// peut pas envoyer le jeton ; chaque titre est refusé.
PlatformPlayback openPlatformPlayback(
  AccessTokenSource tokens,
  AudioQuality Function() quality,
) =>
    (resolver: const UnsupportedStreamResolver(), engine: const SilentEngine());

/// Moteur qui ne lit rien : aucun flux ne lui parvient sur le web.
final class SilentEngine implements AudioEngine {
  const new();

  @override
  Stream<bool> get playing => const Stream.empty();

  @override
  Stream<Duration> get position => const Stream.empty();

  @override
  Stream<void> get completed => const Stream.empty();

  @override
  Stream<PlaybackFailure> get failures => const Stream.empty();

  @override
  Future<Result<Duration?, PlaybackFailure>> load(PlayableAudio source) async =>
      const Err(PlaybackFailure.unsupported);

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}
