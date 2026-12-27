import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';

/// Moteur audio de l'appareil : lit un flux à la fois (ADR 0011).
abstract interface class AudioEngine {
  /// Vrai pendant la lecture, faux en pause ou à l'arrêt.
  Stream<bool> get playing;

  /// Position dans le titre chargé.
  Stream<Duration> get position;

  /// Signalé quand le titre chargé est lu jusqu'au bout.
  Stream<void> get completed;

  /// Erreurs survenues pendant la lecture (réseau perdu, flux illisible).
  Stream<PlaybackFailure> get failures;

  /// Charge l'audio [source] ; donne sa durée si elle est connue.
  Future<Result<Duration?, PlaybackFailure>> load(PlayableAudio source);

  Future<void> play();

  Future<void> pause();

  Future<void> seek(Duration position);

  /// Arrête et décharge le flux.
  Future<void> stop();

  /// Libère le moteur ; il n'est plus utilisable.
  Future<void> dispose();
}
