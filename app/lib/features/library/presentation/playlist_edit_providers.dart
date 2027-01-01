import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/library/application/edit_playlist.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_edits.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/library/presentation/shuffled_playlists_providers.dart';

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
  final shuffled = ref.read(shuffledPlaylistsProvider);
  await DeletePlaylist(ref.read(playlistEditsProvider))(playlist);
  await shuffled.setShuffled(playlist.id, shuffled: false);
  unawaited(replay.replay());
}

/// Retire et déplace des titres d'une même playlist, puis l'envoie au compte
/// dès que possible.
Future<void> arrangePlaylist(
  WidgetRef ref,
  List<PlaylistTrackEdit> edits,
) async {
  final replay = ref.read(outboxReplayProvider.notifier);
  await ArrangePlaylist(ref.read(playlistEditsProvider))(edits);
  unawaited(replay.replay());
}
