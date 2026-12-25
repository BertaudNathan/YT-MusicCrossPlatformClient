import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/actions_menu_button.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_dialog.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';

/// Menu d'une playlist du compte (US-PLAYLIST-04) : la modifier, ou la
/// supprimer après confirmation. Absent d'une playlist que la bibliothèque
/// n'a pas : le compte ne peut pas l'écrire.
class PlaylistActionsButton extends ConsumerWidget {
  const new({required this.details, super.key});

  final PlaylistDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final owned = ref.watch(libraryProvider).value?.playlists ?? const [];
    if (!owned.any((playlist) => playlist.id == details.playlist.id)) {
      return const SizedBox.shrink();
    }
    final description = details.description;
    return ActionsMenuButton(
      label: l10n.playlistActions,
      actions: [
        // Une modification remplace la description : sans la connaître, elle
        // l'effacerait. La synchronisation de la page la donne.
        if (description != null)
          MenuAction(
            label: l10n.playlistEditAction,
            icon: Icons.edit_outlined,
            onSelected: () => unawaited(_edit(context, ref, description)),
          ),
        MenuAction(
          label: l10n.playlistDeleteAction,
          icon: Icons.delete_outline,
          onSelected: () => unawaited(_delete(context, ref)),
        ),
      ],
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
    _say(messenger, l10n.playlistEditedMessage(saved.title.value));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final playlist = details.playlist;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.playlistDeleteTitle,
      message: l10n.playlistDeleteMessage(playlist.title),
      confirmLabel: l10n.playlistDeleteAction,
      cancelLabel: l10n.commonCancel,
    );
    if (!confirmed || !context.mounted) return;
    await deletePlaylist(ref, playlist);
    // La page n'a plus rien à montrer ; ouverte par un lien, elle n'a rien
    // sous elle.
    router.canPop() ? router.pop() : router.go(AppRoutes.library);
    _say(messenger, l10n.playlistDeletedMessage(playlist.title));
  }

  // Un SnackBar est aussi annoncé aux lecteurs d'écran.
  static void _say(ScaffoldMessengerState messenger, String message) =>
      messenger.showSnackBar(SnackBar(content: Text(message)));
}
