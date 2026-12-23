import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/presentation/create_playlist_button.dart';
import 'package:ytmusic_client/features/library/presentation/library_liked_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_playlist_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_controller.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_status.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_creation_providers.dart';

/// Bibliothèque du compte (US-LIBRARY-01) : playlists et titres aimés,
/// toujours lus sur l'appareil (US-OFFLINE-01). Ouvrir la page la
/// synchronise ; un échec laisse la bibliothèque gardée affichée.
class LibraryPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kept = ref.watch(libraryProvider).value;
    final sync = ref.watch(librarySyncProvider);
    final onSync = ref.read(librarySyncProvider.notifier).sync;
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.libraryTitle),
          actions: [
            const CreatePlaylistButton(),
            AppIconButton(
              icon: Icons.sync,
              label: l10n.librarySyncButton,
              onPressed: sync.syncing ? null : onSync,
            ),
          ],
          bottom: kept == null ? null : const _LibraryTabs(),
        ),
        body: SafeArea(
          child: kept == null
              ? _NoLibrary(sync: sync, onRetry: onSync)
              : _LibraryView(library: kept, sync: sync, onSync: onSync),
        ),
      ),
    );
  }
}

class _LibraryTabs extends StatelessWidget implements PreferredSizeWidget {
  const new();

  @override
  Size get preferredSize => const Size.fromHeight(kTextTabBarHeight);

  @override
  Widget build(BuildContext context) => TabBar(
    tabs: [
      Tab(text: context.l10n.libraryPlaylistsTab),
      Tab(text: context.l10n.libraryLikedTab),
    ],
  );
}

/// Bibliothèque gardée : l'état de la synchronisation, puis les onglets.
class _LibraryView extends StatelessWidget {
  const new({required this.library, required this.sync, required this.onSync});

  final Library library;
  final LibrarySyncState sync;
  final Future<void> Function() onSync;

  @override
  Widget build(BuildContext context) => _Tabs(
    status: LibrarySyncStatus(syncedAt: library.syncedAt, sync: sync),
    onSync: onSync,
    children: [
      _PlaylistsTab(playlists: library.playlists),
      LibraryLikedList(tracks: library.likedTracks),
    ],
  );
}

/// Playlists du compte, après celles créées sur l'appareil pas encore
/// envoyées.
class _PlaylistsTab extends ConsumerWidget {
  const new({required this.playlists});

  final List<LibraryPlaylist> playlists;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LibraryPlaylistList(
    playlists: playlists,
    pending: ref.watch(pendingPlaylistsProvider).value ?? const [],
    images: ref.watch(playlistImagesProvider).value ?? const {},
  );
}

class _Tabs extends StatelessWidget {
  const new({
    required this.status,
    required this.onSync,
    required this.children,
  });

  final Widget status;
  final Future<void> Function() onSync;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      status,
      Expanded(
        // Tirer la liste vers le bas synchronise aussi, au doigt.
        child: RefreshIndicator(
          onRefresh: onSync,
          child: TabBarView(children: children),
        ),
      ),
    ],
  );
}

/// Aucune bibliothèque gardée sur l'appareil : la première synchronisation
/// est en cours, ou elle a échoué.
class _NoLibrary extends StatelessWidget {
  const new({required this.sync, required this.onRetry});

  final LibrarySyncState sync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = sync.failure;
    if (sync.syncing || failure == null) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.librarySyncing),
      );
    }
    final offline = failure == LibraryFailure.offline;
    return StateMessage(
      icon: offline ? Icons.cloud_off : Icons.error_outline,
      message: offline
          ? l10n.libraryFirstSyncOffline
          : l10n.libraryFirstSyncFailed,
      actionLabel: l10n.searchRetryButton,
      onAction: onRetry,
    );
  }
}
