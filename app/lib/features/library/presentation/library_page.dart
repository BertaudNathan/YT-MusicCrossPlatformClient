import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_arrangement.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/presentation/create_playlist_button.dart';
import 'package:ytmusic_client/features/library/presentation/library_arrangement_providers.dart';
import 'package:ytmusic_client/features/library/presentation/library_download_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_liked_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_playlist_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/library_saved_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_controller.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_status.dart';
import 'package:ytmusic_client/features/library/presentation/library_toolbar.dart';
import 'package:ytmusic_client/features/library/presentation/no_kept_library.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_creation_providers.dart';

/// Bibliothèque du compte (US-LIBRARY-01) : playlists, albums et artistes
/// enregistrés sur l'appareil (US-LIBRARY-03), titres aimés et téléchargés
/// (US-OFFLINE-02), triés et filtrés (US-LIBRARY-04), toujours lus sur
/// l'appareil (US-OFFLINE-01). Ouvrir la page la synchronise ; un échec laisse
/// la bibliothèque gardée affichée.
class LibraryPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kept = ref.watch(libraryProvider).value;
    final sync = ref.watch(librarySyncProvider);
    final onSync = ref.read(librarySyncProvider.notifier).sync;
    final l10n = context.l10n;
    return DefaultTabController(
      length: LibraryTab.values.length,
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
              ? NoKeptLibrary(sync: sync, onRetry: onSync)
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
    // Cinq onglets : ils défilent plutôt que de couper leur libellé.
    isScrollable: true,
    tabAlignment: TabAlignment.start,
    tabs: [
      Tab(text: context.l10n.libraryPlaylistsTab),
      Tab(text: context.l10n.libraryAlbumsTab),
      Tab(text: context.l10n.libraryArtistsTab),
      Tab(text: context.l10n.libraryLikedTab),
      Tab(text: context.l10n.libraryDownloadsTab),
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
      const LibrarySavedList(kind: LibraryItemKind.album),
      const LibrarySavedList(kind: LibraryItemKind.artist),
      _LikedTab(tracks: library.likedTracks),
      const LibraryDownloadList(),
    ],
  );
}

/// Playlists du compte, après celles créées sur l'appareil pas encore
/// envoyées, rangées et filtrées chacune de leur côté.
class _PlaylistsTab extends ConsumerWidget {
  const new({required this.playlists});

  final List<LibraryPlaylist> playlists;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arrangement = ref.watch(
      libraryArrangementProvider(LibraryTab.playlists),
    );
    final pending = ref.watch(pendingPlaylistsProvider).value ?? const [];
    final shown = arrangement.apply(playlists, title: (p) => p.title);
    final shownPending = arrangement.apply(
      pending,
      title: (p) => p.draft.title.value,
    );
    if (_hidesAll(arrangement, shown.length + shownPending.length)) {
      return LibraryNoMatch(arrangement: arrangement);
    }
    return LibraryPlaylistList(
      playlists: shown,
      pending: shownPending,
      images: ref.watch(playlistImagesProvider).value ?? const {},
    );
  }
}

/// Titres aimés, rangés et filtrés par titre et artistes ; « Lire » lit
/// ceux qui sont montrés.
class _LikedTab extends ConsumerWidget {
  const new({required this.tracks});

  final List<LikedTrack> tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arrangement = ref.watch(libraryArrangementProvider(LibraryTab.liked));
    final shown = arrangement.apply(
      tracks,
      title: (track) => track.title,
      creator: (track) => track.artists.isEmpty
          ? null
          : [for (final artist in track.artists) artist.name].join(', '),
    );
    if (_hidesAll(arrangement, shown.length)) {
      return LibraryNoMatch(arrangement: arrangement);
    }
    return LibraryLikedList(tracks: shown);
  }
}

/// Le filtre a tout caché : une bibliothèque vide garde son propre message.
bool _hidesAll(LibraryArrangement arrangement, int shown) =>
    arrangement.filters && shown == 0;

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
      const LibraryToolbar(),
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
