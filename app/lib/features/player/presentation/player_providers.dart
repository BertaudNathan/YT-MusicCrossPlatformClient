import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_opener.dart';
import 'package:ytmusic_client/features/player/infrastructure/platform_playback.dart';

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
  final playback = ref.watch(playbackOpenerProvider)(tokens);
  final session = PlaybackSession(playback.resolver, playback.engine);
  ref.onDispose(session.close);
  return session;
});

/// Annonces de la lecture : titre qui commence, titre illisible.
final StreamProvider<PlaybackEvent> playbackEventsProvider =
    StreamProvider<PlaybackEvent>(
      (ref) => ref.watch(playbackSessionProvider).events,
    );
