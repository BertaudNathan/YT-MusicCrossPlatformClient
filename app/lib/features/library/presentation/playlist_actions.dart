import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_all_button.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_dialog.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';

/// Écouter une liste de titres, côte à côte : la lire, dans l'ordre ou
/// mélangée, et la télécharger ; [more] suit.
class ListenActions extends StatelessWidget {
  const new({
    required this.title,
    required this.onPlay,
    required this.onShuffle,
    this.downloads = const [],
    this.more = const [],
    super.key,
  });

  /// Nom de la liste, repris par le téléchargement.
  final String title;

  /// `null` s'il n'y a rien à lire : l'action n'est pas proposée.
  final VoidCallback? onPlay;
  final VoidCallback? onShuffle;
  final List<DownloadTrack> downloads;
  final List<Widget> more;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSizes.spaceSm),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSizes.spaceSm,
        runSpacing: AppSizes.spaceSm,
        children: [
          if (onPlay != null)
            AdaptiveActionButton(
              icon: Icons.play_arrow,
              label: l10n.playlistPlayButton,
              onPressed: onPlay,
              variant: AppButtonVariant.primary,
            ),
          if (onShuffle != null)
            AdaptiveActionButton(
              icon: Icons.shuffle,
              label: l10n.playlistShuffleButton,
              onPressed: onShuffle,
            ),
          DownloadAllButton(title: title, tracks: downloads),
          ...more,
        ],
      ),
    );
  }
}

/// Actions d'une playlist, côte à côte : la lire, dans l'ordre ou mélangée,
/// la télécharger,
/// et, si elle est au compte, la modifier ou la supprimer après confirmation
/// (US-PLAYLIST-04). Une playlist que la bibliothèque n'a pas ne peut pas
/// être écrite.
class PlaylistActions extends ConsumerWidget {
  const new({
    required this.details,
    required this.onPlay,
    required this.onShuffle,
    required this.onArrange,
    this.downloads = const [],
    super.key,
  });

  final PlaylistDetails details;

  /// `null` si la playlist n'a rien à lire : l'action n'est pas proposée.
  final VoidCallback? onPlay;
  final VoidCallback? onShuffle;

  /// Ouvre le mode édition des titres ; `null` s'il n'y en a pas.
  final VoidCallback? onArrange;

  /// Titres que « Télécharger » garde sur l'appareil (US-OFFLINE-02).
  final List<DownloadTrack> downloads;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenActions(
    title: details.playlist.title,
    onPlay: onPlay,
    onShuffle: onShuffle,
    downloads: downloads,
    more: [
      if (watchEditable(ref, details.playlist.id))
        ..._editButtons(context, ref),
    ],
  );

  List<Widget> _editButtons(BuildContext context, WidgetRef ref) {
    final description = details.description;
    return [
      AdaptiveActionButton(
        icon: Icons.checklist,
        label: context.l10n.playlistArrangeAction,
        onPressed: onArrange,
      ),
      AdaptiveActionButton(
        icon: Icons.edit_outlined,
        label: context.l10n.playlistEditAction,
        // Une modification remplace la description : sans la connaître, elle
        // l'effacerait. La synchronisation de la page la donne.
        onPressed: description == null
            ? null
            : () => unawaited(_edit(context, ref, description)),
      ),
      AdaptiveActionButton(
        icon: Icons.delete_outline,
        label: context.l10n.playlistDeleteAction,
        onPressed: () => unawaited(_delete(context, ref)),
        variant: AppButtonVariant.danger,
      ),
    ];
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
