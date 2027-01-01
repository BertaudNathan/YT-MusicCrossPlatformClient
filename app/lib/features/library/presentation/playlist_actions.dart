import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/confirm_dialog.dart';
import 'package:ytmusic_client/core/ui/components/page_actions.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_all_button.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_edit_providers.dart';
import 'package:ytmusic_client/features/library/presentation/shuffled_playlists_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/play_results.dart';

/// Écouter une playlist, côte à côte : la lire, choisir si « Lire » la lance
/// dans l'ordre ou en aléatoire, et la télécharger ; [more] suit.
class ListenActions extends ConsumerWidget {
  const new({
    required this.title,
    required this.playlist,
    required this.tracks,
    required this.onPlayInOrder,
    this.downloads = const [],
    this.more = const [],
    super.key,
  });

  /// Nom de la liste, repris par le téléchargement.
  final String title;

  /// Playlist dont le choix de lecture est gardé.
  final LibraryId playlist;

  /// Titres lisibles ; vide, rien n'est proposé pour les lire.
  final List<TrackResult> tracks;
  final VoidCallback onPlayInOrder;
  final List<DownloadTrack> downloads;
  final List<Widget> more;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final shuffled = ref.watch(playlistShuffledProvider(playlist));
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSizes.spaceSm),
      child: PageActions(
        primary: tracks.isEmpty
            ? null
            : AdaptiveActionButton(
                icon: Icons.play_arrow,
                label: l10n.playlistPlayButton,
                onPressed: shuffled
                    ? () => _shuffleAll(ref, tracks)
                    : onPlayInOrder,
                variant: AppButtonVariant.primary,
              ),
        actions: [
          if (tracks.isNotEmpty)
            AdaptiveActionButton(
              icon: shuffled ? Icons.shuffle_on_outlined : Icons.shuffle,
              label: l10n.playlistShuffleButton,
              toggled: shuffled,
              onPressed: ref
                  .read(playlistShuffledProvider(playlist).notifier)
                  .toggle,
            ),
          DownloadAllButton(title: title, tracks: downloads),
          ...more,
        ],
      ),
    );
  }
}

/// Actions d'une playlist, côte à côte : l'écouter ([ListenActions]) et, si
/// elle est au compte, modifier ses titres ou la supprimer après confirmation
/// (US-PLAYLIST-04). Une playlist que la bibliothèque n'a pas ne peut pas
/// être écrite.
class PlaylistActions extends ConsumerWidget {
  const new({
    required this.details,
    required this.tracks,
    required this.onPlayInOrder,
    required this.onArrange,
    this.downloads = const [],
    super.key,
  });

  final PlaylistDetails details;

  /// Titres lisibles.
  final List<TrackResult> tracks;
  final VoidCallback onPlayInOrder;

  /// Ouvre le mode édition des titres ; `null` s'il n'y en a pas.
  final VoidCallback? onArrange;

  /// Titres que « Télécharger » garde sur l'appareil (US-OFFLINE-02).
  final List<DownloadTrack> downloads;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenActions(
    title: details.playlist.title,
    playlist: details.playlist.id,
    tracks: tracks,
    onPlayInOrder: onPlayInOrder,
    downloads: downloads,
    more: [
      if (watchEditable(ref, details.playlist.id))
        ..._editButtons(context, ref),
    ],
  );

  List<Widget> _editButtons(BuildContext context, WidgetRef ref) => [
    AdaptiveActionButton(
      icon: Icons.checklist,
      label: context.l10n.playlistArrangeAction,
      onPressed: onArrange,
    ),
    AdaptiveActionButton(
      icon: Icons.delete_outline,
      label: context.l10n.playlistDeleteAction,
      onPressed: () => unawaited(_delete(context, ref)),
      variant: AppButtonVariant.danger,
    ),
  ];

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

/// Lit toute la playlist dans un ordre mélangé : un titre au hasard d'abord,
/// puis l'aléatoire du lecteur, qu'on peut désactiver ensuite.
void _shuffleAll(WidgetRef ref, List<TrackResult> results) {
  final queue = queueFrom(results, results[Random().nextInt(results.length)]);
  final player = ref.read(playerControllerProvider.notifier);
  unawaited(
    player.playAll(queue.tracks, queue.index).then((_) {
      if (ref.read(playerControllerProvider).queue?.shuffled ?? true) return;
      player.toggleShuffle();
    }),
  );
}
