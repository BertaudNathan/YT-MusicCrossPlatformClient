import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_frame.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Playlists du compte, dans l'ordre de YouTube ; une playlist touchée
/// ouvre sa page (US-PLAYLIST-06).
class LibraryPlaylistList extends StatelessWidget {
  const new({required this.playlists, super.key});

  final List<LibraryPlaylist> playlists;

  @override
  Widget build(BuildContext context) {
    if (playlists.isEmpty) {
      return StateMessage(
        icon: Icons.queue_music,
        message: context.l10n.libraryNoPlaylists,
      );
    }
    return readableWidth(
      ListView.builder(
        itemCount: playlists.length,
        itemBuilder: (context, index) => LibraryPlaylistTile(
          playlist: playlists[index],
          onOpen: () => openPlaylistPage(context, playlists[index].id.value),
        ),
      ),
    );
  }
}

/// Une playlist : pochette, titre, nombre de titres et visibilité, lus d'un
/// seul tenant par les lecteurs d'écran ; la toucher l'ouvre.
class LibraryPlaylistTile extends StatelessWidget {
  const new({required this.playlist, required this.onOpen, super.key});

  final LibraryPlaylist playlist;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: ListTile(
        onTap: onOpen,
        leading: ArtworkImage(
          uri: playlist.artwork?.uri,
          placeholder: Icons.queue_music,
        ),
        title: Text(
          playlist.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          [
            l10n.libraryTrackCount(playlist.trackCount),
            visibilityLabel(playlist.visibility, l10n),
          ].join(l10n.searchDetailsSeparator),
        ),
      ),
    );
  }
}

/// Libellé de la visibilité d'une playlist.
String visibilityLabel(PlaylistVisibility visibility, AppLocalizations l10n) =>
    switch (visibility) {
      PlaylistVisibility.public => l10n.libraryVisibilityPublic,
      PlaylistVisibility.unlisted => l10n.libraryVisibilityUnlisted,
      PlaylistVisibility.private => l10n.libraryVisibilityPrivate,
    };
