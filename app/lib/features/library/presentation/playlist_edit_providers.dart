import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/library/application/edit_playlist.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_edits.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';

/// Playlists modifiées ou supprimées : appliquées à ce que l'appareil garde
/// et mises en file d'envoi.
final playlistEditsProvider = Provider<PlaylistEdits>(
  (ref) =>
      OutboxPlaylistEdits(ref.watch(outboxProvider), ref.watch(clockProvider), (
        library: ref.watch(keptLibraryProvider),
        playlists: ref.watch(keptPlaylistsProvider),
        images: ref.watch(keptPlaylistImagesProvider),
      )),
);

/// Vrai si la bibliothèque a la playlist [id] : une autre ne peut pas être
/// écrite.
bool watchEditable(WidgetRef ref, LibraryId id) =>
    ref.watch(libraryProvider).value?.playlists.any((p) => p.id == id) ?? false;

/// Modifie la playlist [id], puis l'envoie au compte dès que possible.
Future<void> updatePlaylist(
  WidgetRef ref,
  LibraryId id,
  PlaylistDraft draft,
) async {
  final replay = ref.read(outboxReplayProvider.notifier);
  await UpdatePlaylist(ref.read(playlistEditsProvider))(id, draft);
  unawaited(replay.replay());
}

/// Supprime [playlist], puis l'envoie au compte dès que possible.
Future<void> deletePlaylist(WidgetRef ref, LibraryPlaylist playlist) async {
  // Lu avant : supprimer la playlist retire de l'écran qui l'a demandé.
  final replay = ref.read(outboxReplayProvider.notifier);
  await DeletePlaylist(ref.read(playlistEditsProvider))(playlist);
  unawaited(replay.replay());
}

/// Retire [track] de [playlist] ([keep] : voir [PlaylistEdits.remove]), puis
/// l'envoie au compte dès que possible.
Future<void> removeFromPlaylist(
  WidgetRef ref,
  LibraryPlaylist playlist,
  PlaylistTrack track, {
  required int keep,
}) async {
  final replay = ref.read(outboxReplayProvider.notifier);
  final remove = RemoveFromPlaylist(ref.read(playlistEditsProvider));
  await remove(playlist, track, keep: keep);
  unawaited(replay.replay());
}

/// Place [track] juste après [after] dans [playlist], ou au début, puis
/// l'envoie au compte dès que possible.
Future<void> moveInPlaylist(
  WidgetRef ref,
  LibraryPlaylist playlist,
  PlaylistTrack track, {
  required PlaylistRow? after,
}) async {
  final replay = ref.read(outboxReplayProvider.notifier);
  final move = MoveInPlaylist(ref.read(playlistEditsProvider));
  await move(playlist, track, after: after);
  unawaited(replay.replay());
}
