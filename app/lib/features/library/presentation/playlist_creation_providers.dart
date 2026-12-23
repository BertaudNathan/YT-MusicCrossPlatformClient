import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/library/application/create_playlist.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_creations.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';

/// Créations de playlists, gardées dans la file d'envoi de l'espace du
/// compte.
final playlistCreationsProvider = Provider<PlaylistCreations>(
  (ref) => OutboxPlaylistCreations(
    ref.watch(outboxProvider),
    ref.watch(clockProvider),
  ),
);

/// Playlists créées sur l'appareil, pas encore envoyées au compte.
final StreamProvider<List<PendingPlaylist>> pendingPlaylistsProvider =
    StreamProvider.autoDispose<List<PendingPlaylist>>(
      (ref) => ref.watch(playlistCreationsProvider).watchPending(),
    );

/// Crée la playlist [draft] sur l'appareil, puis l'envoie au compte dès que
/// possible.
Future<void> createPlaylist(WidgetRef ref, PlaylistDraft draft) async {
  await CreatePlaylist(ref.read(playlistCreationsProvider))(draft);
  unawaited(ref.read(outboxReplayProvider.notifier).replay());
}
