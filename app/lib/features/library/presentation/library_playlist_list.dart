import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/components/tile_columns.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_creation.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';
import 'package:ytmusic_client/features/library/presentation/library_liked_list.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Playlists du compte : en tête celle des titres aimés ([likedCount] titres,
/// `null` si le filtre la cache), puis celles créées sur l'appareil et pas
/// encore envoyées, puis celles du compte dans l'ordre de YouTube ; une
/// playlist touchée ouvre sa page (US-PLAYLIST-06).
class LibraryPlaylistList extends StatelessWidget {
  const new({
    required this.playlists,
    this.likedCount,
    this.pending = const [],
    this.images = const {},
    super.key,
  });

  final List<LibraryPlaylist> playlists;
  final int? likedCount;
  final List<PendingPlaylist> pending;

  /// Images choisies sur l'appareil, montrées à la place des pochettes.
  final Map<LibraryId, PlaylistImage> images;

  @override
  Widget build(BuildContext context) {
    final liked = likedCount;
    final tiles = <Widget Function(BuildContext)>[
      if (liked != null) (_) => LikedPlaylistTile(count: liked),
      for (final playlist in pending)
        (_) => PendingPlaylistTile(playlist: playlist),
      for (final playlist in playlists)
        (context) => _tile(context, playlist, images),
      if (playlists.isEmpty && pending.isEmpty)
        (context) => StateMessage(
          icon: Icons.queue_music,
          message: context.l10n.libraryNoPlaylists,
        ),
    ];
    return TileColumnsList(
      // Seul, le message d'une bibliothèque vide garde toute la largeur.
      maxColumns: playlists.isEmpty && pending.isEmpty ? 1 : 3,
      itemCount: tiles.length,
      itemBuilder: (context, index) => tiles[index](context),
    );
  }
}

/// Playlist automatique des titres aimés, toujours en tête ; la toucher
/// l'ouvre.
class LikedPlaylistTile extends StatelessWidget {
  const new({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: ListTile(
        onTap: () => unawaited(context.push(AppRoutes.liked)),
        leading: const ArtworkImage(uri: null, placeholder: Icons.favorite),
        title: Text(l10n.likedPlaylistTitle),
        subtitle: Text(likedDetails(count, l10n)),
      ),
    );
  }
}

Widget _tile(
  BuildContext context,
  LibraryPlaylist playlist,
  Map<LibraryId, PlaylistImage> images,
) => LibraryPlaylistTile(
  playlist: playlist,
  image: images[playlist.id],
  onOpen: () => openPlaylistPage(context, playlist.id.value),
);

/// Une playlist créée sur l'appareil, pas encore envoyée : elle n'a pas
/// encore de page à ouvrir.
class PendingPlaylistTile extends StatelessWidget {
  const new({required this.playlist, super.key});

  final PendingPlaylist playlist;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = playlist.draft;
    return MergeSemantics(
      child: ListTile(
        leading: ArtworkImage(
          uri: null,
          bytes: draft.image?.bytes,
          placeholder: Icons.queue_music,
        ),
        title: Text(
          draft.title.value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          [
            l10n.libraryPlaylistNotSynced,
            visibilityLabel(draft.visibility, l10n),
          ].join(l10n.searchDetailsSeparator),
        ),
      ),
    );
  }
}

/// Une playlist : pochette, titre, nombre de titres et visibilité, lus d'un
/// seul tenant par les lecteurs d'écran ; la toucher l'ouvre.
class LibraryPlaylistTile extends StatelessWidget {
  const new({
    required this.playlist,
    required this.onOpen,
    this.image,
    super.key,
  });

  final LibraryPlaylist playlist;
  final VoidCallback onOpen;

  /// Image choisie sur l'appareil, montrée à la place de la pochette.
  final PlaylistImage? image;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: ListTile(
        onTap: onOpen,
        leading: ArtworkImage(
          uri: playlist.artwork?.uri,
          bytes: image?.bytes,
          placeholder: Icons.queue_music,
        ),
        title: Text(
          playlist.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(playlistDetails(playlist, l10n)),
      ),
    );
  }
}

/// Nombre de titres et visibilité d'une playlist.
String playlistDetails(LibraryPlaylist playlist, AppLocalizations l10n) => [
  l10n.libraryTrackCount(playlist.trackCount),
  visibilityLabel(playlist.visibility, l10n),
].join(l10n.searchDetailsSeparator);

/// Libellé de la visibilité d'une playlist.
String visibilityLabel(PlaylistVisibility visibility, AppLocalizations l10n) =>
    switch (visibility) {
      PlaylistVisibility.public => l10n.libraryVisibilityPublic,
      PlaylistVisibility.unlisted => l10n.libraryVisibilityUnlisted,
      PlaylistVisibility.private => l10n.libraryVisibilityPrivate,
    };
