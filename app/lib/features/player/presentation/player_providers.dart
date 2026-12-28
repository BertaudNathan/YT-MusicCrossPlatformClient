import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/downloaded_tracks.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/application/system_controls_link.dart';
import 'package:ytmusic_client/features/player/domain/playback_opener.dart';
import 'package:ytmusic_client/features/player/domain/system_media_controls.dart';
import 'package:ytmusic_client/features/player/infrastructure/local_first_resolver.dart';
import 'package:ytmusic_client/features/player/infrastructure/no_system_media_controls.dart';
import 'package:ytmusic_client/features/player/infrastructure/platform_playback.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_controller.dart';

/// Résolution et lecture de la plateforme, remplacées dans les tests.
final playbackOpenerProvider = Provider<PlaybackOpener>(
  (ref) => openPlatformPlayback,
);

/// Session de lecture du compte connecté : se déconnecter ou changer de
/// compte arrête la lecture et oublie la file.
final playbackSessionProvider = Provider<PlaybackSession>((ref) {
  ref.watch(
    authStateProvider.select(
      (state) => state is Authenticated ? state.account.id : null,
    ),
  );
  final tokens = ref.watch(sessionKeeperProvider);
  final playback = ref.watch(playbackOpenerProvider)(
    tokens,
    // Relue à chaque flux : suit le réseau sans recréer la session.
    () => ref.read(currentAudioQualityProvider),
  );
  final session = PlaybackSession(
    // Un titre téléchargé se lit sur l'appareil, réseau ou non.
    LocalFirstResolver(
      ref.watch(localTracksProvider),
      playback.resolver,
      offline: () =>
          ref.read(connectivityStatusProvider).value ==
          ConnectivityStatus.offline,
    ),
    playback.engine,
  );
  ref.onDispose(session.close);
  return session;
});

/// Annonces de la lecture : titre qui commence, titre illisible.
final StreamProvider<PlaybackEvent> playbackEventsProvider =
    StreamProvider<PlaybackEvent>(
      (ref) => ref.watch(playbackSessionProvider).events,
    );

/// Contrôles média du système, ouverts au lancement (`main`) ; aucun dans
/// les tests ni sur le web.
final systemMediaControlsProvider = Provider<SystemMediaControls>(
  (ref) => const NoSystemMediaControls(),
);

/// Contrôles du système reliés à la session du compte connecté
/// (US-PLAYER-02) ; retirés à la déconnexion.
final systemControlsLinkProvider = Provider<SystemControlsLink>((ref) {
  final link = SystemControlsLink(
    ref.watch(playbackSessionProvider),
    ref.watch(systemMediaControlsProvider),
  );
  ref.onDispose(() => unawaited(link.dispose()));
  return link;
});
