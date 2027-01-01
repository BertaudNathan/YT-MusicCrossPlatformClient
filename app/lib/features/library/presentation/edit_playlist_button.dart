import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_dialog.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';

/// « Modifier », à côté du nom d'une playlist : son nom, sa description, sa
/// visibilité et son image (US-PLAYLIST-04). Absent si elle n'est pas au
/// compte.
class EditPlaylistButton extends ConsumerWidget {
  const new({required this.details, super.key});

  final PlaylistDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!watchEditable(ref, details.playlist.id)) {
      return const SizedBox.shrink();
    }
    final description = details.description;
    return AppIconButton(
      icon: Icons.edit_outlined,
      label: context.l10n.playlistEditAction,
      // Une modification remplace la description : sans la connaître, elle
      // l'effacerait. La synchronisation de la page la donne.
      onPressed: description == null
          ? null
          : () => unawaited(_edit(context, ref, description)),
    );
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    String description,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final playlist = details.playlist;
    final saved = await showPlaylistDialog(
      context,
      ref,
      title: l10n.playlistEditTitle,
      initial: (
        title: playlist.title,
        description: description,
        visibility: playlist.visibility,
        artwork: playlist.artwork,
        image: ref.read(playlistImagesProvider).value?[playlist.id],
      ),
      onSubmit: (draft) => updatePlaylist(ref, playlist.id, draft),
    );
    if (saved == null) return;
    // Un SnackBar est aussi annoncé aux lecteurs d'écran.
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.playlistEditedMessage(saved.title.value))),
    );
  }
}
