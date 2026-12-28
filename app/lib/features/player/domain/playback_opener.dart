import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/features/player/domain/audio_engine.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';

/// Résolution et lecture de la plateforme.
typedef PlatformPlayback = ({StreamResolver resolver, AudioEngine engine});

/// Ouvre la lecture de la plateforme ; [AccessTokenSource] authentifie les
/// flux relayés par le serveur (ADR 0011), `quality` donne le débit à
/// demander au moment de chaque flux (US-PLAYER-05).
typedef PlaybackOpener = PlatformPlayback Function(
  AccessTokenSource tokens,
  AudioQuality Function() quality,
);
