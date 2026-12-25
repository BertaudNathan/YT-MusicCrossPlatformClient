import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/form_dialog.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/application/edit_playlist.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/presentation/library_playlist_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_controller.dart';
import 'package:ytmusic_client/features/library/presentation/no_kept_library.dart';
import 'package:ytmusic_client/features/library/presentation/outbox_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';

/// Demande à quelle playlist du compte ajouter [track], l'y ajoute tout de
/// suite sur l'appareil, même hors-ligne, puis l'envoie dès que possible
/// (US-PLAYLIST-02).
Future<void> addToPlaylist(
  BuildContext context,
  WidgetRef ref,
  PlaylistTrack track,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  // Lus avant le choix : la liste d'où vient le titre peut avoir disparu.
  final add = AddToPlaylist(ref.read(playlistEditsProvider));
  final replay = ref.read(outboxReplayProvider.notifier);
  final playlist = await showFormDialog<LibraryPlaylist>(
    context,
    title: l10n.trackAddToPlaylist,
    builder: (_) => const _PlaylistChoice(),
  );
  if (playlist == null) return;
  final added = await add(playlist, track);
  if (added) unawaited(replay.replay());
  // Un SnackBar est aussi annoncé aux lecteurs d'écran.
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        added
            ? l10n.playlistTrackAdded(track.title, playlist.title)
            : l10n.playlistTrackAlreadyThere(track.title, playlist.title),
      ),
    ),
  );
}

/// Playlists du compte gardées sur l'appareil ; la bibliothèque n'est
/// synchronisée que si elle ne l'a jamais été.
class _PlaylistChoice extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kept = ref.watch(libraryProvider);
    if (kept.isLoading) return const SizedBox.shrink();
    final library = kept.value;
    if (library == null) {
      return NoKeptLibrary(
        sync: ref.watch(librarySyncProvider),
        onRetry: ref.read(librarySyncProvider.notifier).sync,
      );
    }
    if (library.playlists.isEmpty) {
      return StateMessage(
        icon: Icons.queue_music,
        message: context.l10n.libraryNoPlaylists,
        detail: context.l10n.playlistChoiceNone,
      );
    }
    final images = ref.watch(playlistImagesProvider).value ?? const {};
    return ListView(
      shrinkWrap: true,
      children: [
        for (final playlist in library.playlists)
          LibraryPlaylistTile(
            playlist: playlist,
            image: images[playlist.id],
            onOpen: () => Navigator.of(context).pop(playlist),
          ),
      ],
    );
  }
}
