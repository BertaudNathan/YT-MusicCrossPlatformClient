import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_controller.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_status.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_actions_button.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_track_list.dart';

/// Route de la page d'une playlist, placée par le routeur sous la garde
/// d'authentification. Un chemin peut venir d'un lien : son identifiant est
/// revalidé (A03).
final GoRoute playlistRoute = GoRoute(
  path: AppRoutes.playlist,
  builder: (context, state) => LibraryId.create(
    LibraryItemKind.playlist,
    state.pathParameters['playlistId'] ?? '',
  ).fold((id) => PlaylistPage(id: id), (_) => const _MissingPlaylistPage()),
);

/// Playlist du compte (US-PLAYLIST-06), toujours lue sur l'appareil. Ouvrir
/// la page la synchronise ; un échec laisse la playlist gardée affichée.
class PlaylistPage extends ConsumerWidget {
  const new({required this.id, super.key});

  final LibraryId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kept = ref.watch(playlistProvider(id)).value;
    final sync = ref.watch(playlistSyncProvider(id));
    final onSync = ref.read(playlistSyncProvider(id).notifier).sync;
    // Une playlist qui n'existe plus est oubliée : son message remplace tout.
    final gone = sync.failure == LibraryFailure.notFound;
    return Scaffold(
      appBar: AppBar(
        title: kept == null || gone ? null : Text(kept.playlist.title),
        actions: [
          if (!gone)
            AppIconButton(
              icon: Icons.sync,
              label: context.l10n.playlistSyncButton,
              onPressed: sync.syncing ? null : onSync,
            ),
          if (kept != null && !gone) PlaylistActionsButton(details: kept),
        ],
      ),
      body: SafeArea(
        child: kept == null || gone
            ? _NoPlaylist(sync: sync, onRetry: onSync)
            : _PlaylistView(details: kept, sync: sync, onSync: onSync),
      ),
    );
  }
}

/// Playlist gardée : l'état de la synchronisation, puis ses titres.
class _PlaylistView extends StatelessWidget {
  const new({required this.details, required this.sync, required this.onSync});

  final PlaylistDetails details;
  final LibrarySyncState sync;
  final Future<void> Function() onSync;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      LibrarySyncStatus(
        syncedAt: details.syncedAt,
        sync: sync,
        subject: SyncSubject.playlist,
      ),
      Expanded(
        // Tirer la liste vers le bas synchronise aussi, au doigt.
        child: RefreshIndicator(
          onRefresh: onSync,
          child: PlaylistTrackList(details: details),
        ),
      ),
    ],
  );
}

/// Aucune playlist gardée sur l'appareil : la première synchronisation est
/// en cours, elle a échoué, ou la playlist n'existe plus.
class _NoPlaylist extends StatelessWidget {
  const new({required this.sync, required this.onRetry});

  final LibrarySyncState sync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = sync.failure;
    if (sync.syncing || failure == null) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.playlistSyncing),
      );
    }
    if (failure == LibraryFailure.notFound) {
      return StateMessage(
        icon: Icons.search_off,
        message: l10n.playlistNotFound,
      );
    }
    final offline = failure == LibraryFailure.offline;
    return StateMessage(
      icon: offline ? Icons.cloud_off : Icons.error_outline,
      message: offline
          ? l10n.playlistFirstSyncOffline
          : l10n.playlistFirstSyncFailed,
      actionLabel: l10n.searchRetryButton,
      onAction: onRetry,
    );
  }
}

/// Adresse de playlist invalide : aucune playlist ne peut y être.
class _MissingPlaylistPage extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: StateMessage(
        icon: Icons.search_off,
        message: context.l10n.playlistNotFound,
      ),
    ),
  );
}
