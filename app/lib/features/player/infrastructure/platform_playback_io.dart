import 'dart:io';

import 'package:dio/dio.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/infrastructure/api_client.dart';
import 'package:ytmusic_client/features/player/domain/playback_opener.dart';
import 'package:ytmusic_client/features/player/infrastructure/just_audio_engine.dart';
import 'package:ytmusic_client/features/player/infrastructure/relay_stream_resolver.dart';

/// Prépare la lecture avant le lancement de l'app : `media_kit` sous
/// Windows et Linux, où `just_audio` n'a pas de moteur.
void preparePlayback() => JustAudioMediaKit.ensureInitialized();

/// Audio relayé par le serveur, lu par `just_audio` (ADR 0011).
PlatformPlayback openPlatformPlayback(AccessTokenSource tokens) => (
  resolver: RelayStreamResolver(
    tokens,
    Dio(apiBaseOptions()),
    // AVPlayer ne lit pas l'Opus/WebM.
    mp4Only: Platform.isIOS || Platform.isMacOS,
  ),
  engine: JustAudioEngine(AudioPlayer()),
);
