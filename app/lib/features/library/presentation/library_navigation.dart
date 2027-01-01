import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/side_navigation.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/presentation/create_playlist_button.dart';
import 'package:ytmusic_client/features/library/presentation/library_liked_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_playlist_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/library_sync_controller.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_creation_providers.dart';

/// Barre latérale du compte : [destinations], « Créer une playlist », puis
/// ses playlists, lues sur l'appareil : celle des titres aimés, celles pas
/// encore envoyées, et celles du compte.
class LibraryNavigation extends ConsumerStatefulWidget {
  const new({
    required this.destinations,
    required this.path,
    required this.onOpen,
    super.key,
  });

  final List<Widget> destinations;

  /// Chemin de la page affichée.
  final String path;

  /// Ouvre la page d'un chemin.
  final ValueChanged<String> onOpen;

  @override
  ConsumerState<LibraryNavigation> createState() => _LibraryNavigationState();
}

class _LibraryNavigationState extends ConsumerState<LibraryNavigation> {
  /// Synchronise la bibliothèque une fois, puis la laisse : sa page doit
  /// encore pouvoir la synchroniser en s'ouvrant.
  late final ProviderSubscription<LibrarySyncState> _sync;

  @override
  void initState() {
    super.initState();
    _sync = ref.listenManual(librarySyncProvider, (_, sync) {
      if (!sync.syncing) _sync.close();
    });
  }

  @override
  Widget build(BuildContext context) => SideNavigation(
    destinations: widget.destinations,
    action: const CreatePlaylistButton(),
    entries: _playlists(context),
  );

  List<Widget> _playlists(BuildContext context) {
    final l10n = context.l10n;
    final library = ref.watch(libraryProvider).value;
    final pending = ref.watch(pendingPlaylistsProvider).value ?? const [];
    return [
      if (library != null)
        _tile(
          l10n.likedPlaylistTitle,
          likedDetails(library.likedTracks.length, l10n),
          AppRoutes.liked,
        ),
      for (final playlist in pending)
        SideNavigationTile(
          label: playlist.draft.title.value,
          subtitle: l10n.libraryPlaylistNotSynced,
          selected: false,
          onOpen: null,
        ),
      for (final playlist in library?.playlists ?? const <LibraryPlaylist>[])
        _tile(
          playlist.title,
          playlistDetails(playlist, l10n),
          AppRoutes.playlistOf(playlist.id.value),
        ),
    ];
  }

  Widget _tile(String label, String subtitle, String path) =>
      SideNavigationTile(
        label: label,
        subtitle: subtitle,
        selected: widget.path == path,
        onOpen: () => widget.onOpen(path),
      );
}
