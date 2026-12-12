import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:dio/dio.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/infrastructure/api_client.dart';
import 'package:ytmusic_client/features/player/domain/playback_opener.dart';
import 'package:ytmusic_client/features/player/domain/system_media_controls.dart';
import 'package:ytmusic_client/features/player/infrastructure/audio_service_controls.dart';
import 'package:ytmusic_client/features/player/infrastructure/just_audio_engine.dart';
import 'package:ytmusic_client/features/player/infrastructure/no_system_media_controls.dart';
import 'package:ytmusic_client/features/player/infrastructure/relay_stream_resolver.dart';

/// Prépare la lecture avant le lancement de l'app : `media_kit` sous
/// Windows et Linux, où `just_audio` n'a pas de moteur.
void preparePlayback() => JustAudioMediaKit.ensureInitialized();

/// Contrôles du système (US-PLAYER-02, ADR 0012) : service de premier plan
/// et notification sur Android, écran verrouillé sur iOS, contrôles média de
/// Windows et MPRIS sous Linux. Sans eux, la lecture marche quand même, app
/// au premier plan.
Future<SystemMediaControls> openSystemControls(SystemControlTexts texts) async {
  try {
    return await AudioService.init<AudioServiceControls>(
      builder: () => AudioServiceControls(
        texts,
        // Cache disque de flutter_cache_manager, partagé par l'app : vidé à
        // la déconnexion et au changement de compte (docs/rgpd).
        forgetArtwork: () => AudioService.cacheManager.emptyCache(),
      ),
      config: AudioServiceConfig(
        androidNotificationChannelId:
            'io.github.bertaudnathan.ytmusic_client'
            '.playback',
        androidNotificationChannelName: texts.channel,
      ),
    );
  } on Exception {
    return const NoSystemMediaControls();
  }
}

/// Audio relayé par le serveur, lu par `just_audio` (ADR 0011).
PlatformPlayback openPlatformPlayback(
  AccessTokenSource tokens,
  AudioQuality Function() quality,
) => (
  resolver: RelayStreamResolver(
    tokens,
    Dio(apiBaseOptions()),
    // AVPlayer ne lit pas l'Opus/WebM.
    mp4Only: Platform.isIOS || Platform.isMacOS,
    quality: quality,
  ),
  engine: JustAudioEngine(AudioPlayer()),
);
