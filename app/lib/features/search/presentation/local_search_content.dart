import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_track_of.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';
import 'package:ytmusic_client/features/library/presentation/library_liked_list.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/saved_items_providers.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Ce que la recherche hors connexion parcourt (US-SEARCH-03) : les titres
/// téléchargés d'abord, lisibles sans réseau, puis la bibliothèque gardée
/// (titres aimés, playlists, albums et artistes enregistrés).
final Provider<List<SearchResult>> localSearchContentProvider =
    Provider.autoDispose<List<SearchResult>>((ref) {
      final downloads = ref.watch(downloadsProvider).value ?? const [];
      final library = ref.watch(libraryProvider).value;
      final saved = ref.watch(savedItemsProvider).value ?? const [];
      return [
        for (final download in downloads)
          if (download.status == DownloadStatus.done)
            ?resultOfDownload(download.track),
        ...?library?.likedTracks.map(trackResultOf).nonNulls,
        ...?library?.playlists.map(_playlistResultOf).nonNulls,
        ...saved.map(_savedResultOf).nonNulls,
      ];
    });

PlaylistResult? _playlistResultOf(LibraryPlaylist playlist) =>
    CatalogId.create(CatalogKind.playlist, playlist.id.value).fold(
      (id) => PlaylistResult(
        id: id,
        title: playlist.title,
        artwork: playlist.artwork,
      ),
      (_) => null,
    );

SearchResult? _savedResultOf(SavedItem item) => switch (item.id.kind) {
  LibraryItemKind.album =>
    CatalogId.create(CatalogKind.album, item.id.value).fold(
      (id) => AlbumResult(
        id: id,
        title: item.title,
        artists: [?item.subtitle],
        artwork: item.artwork,
      ),
      (_) => null,
    ),
  LibraryItemKind.artist =>
    CatalogId.create(CatalogKind.artist, item.id.value).fold(
      (id) => ArtistResult(id: id, title: item.title, artwork: item.artwork),
      (_) => null,
    ),
  _ => null,
};
