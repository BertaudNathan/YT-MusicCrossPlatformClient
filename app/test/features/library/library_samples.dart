import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';

/// Données de test fictives partagées par les tests de la feature library.
final DateTime syncedAt = DateTime.utc(2026, 12, 14, 9, 30);

LibraryId libraryIdOf(LibraryItemKind kind, String raw) => LibraryId.create(
  kind,
  raw,
).fold((id) => id, (f) => throw StateError(f.code));

final ArtworkUrl art = ArtworkUrl.parse(
  'https://i.ytimg.com/vi/5NV6Rdv1a3I/maxresdefault.jpg',
)!;

final LibraryPlaylist running = LibraryPlaylist(
  id: libraryIdOf(LibraryItemKind.playlist, 'PLGfGJFH5ltY8'),
  title: 'Pour courir',
  trackCount: 42,
  visibility: PlaylistVisibility.private,
  artwork: art,
);

final LibraryPlaylist party = LibraryPlaylist(
  id: libraryIdOf(LibraryItemKind.playlist, 'PLparty'),
  title: 'Soirée',
  trackCount: 1,
  visibility: PlaylistVisibility.public,
);

/// Artiste et album de Get Lucky, tels que YouTube Music les donne.
final Credit daftPunk = Credit(
  'Daft Punk',
  pageId: 'UCRr1xG_2WIDs18a6cIiCxeA',
  artwork: ArtworkUrl.parse('https://lh3.googleusercontent.com/daft=w1080'),
);

/// Second artiste de Get Lucky, sans photo connue.
const Credit pharrell = Credit(
  'Pharrell Williams',
  pageId: 'UCQrGy1Ho1XUYpWpNlOz2xXQ',
);
const Credit randomAccessMemories = Credit(
  'Random Access Memories',
  pageId: 'MPREb_K8qWMWVqXGi',
);

final LikedTrack getLucky = LikedTrack(
  id: libraryIdOf(LibraryItemKind.track, '5NV6Rdv1a3I'),
  title: 'Get Lucky',
  artists: [daftPunk, pharrell],
  album: randomAccessMemories,
  duration: const Duration(minutes: 4, seconds: 8),
  artwork: art,
);

final LikedTrack giveLifeBack = LikedTrack(
  id: libraryIdOf(LibraryItemKind.track, 'IluRBvnYMoY'),
  title: 'Give Life Back to Music',
);

/// Bibliothèque type : deux playlists et deux titres aimés.
final Library sampleLibrary = Library(
  syncedAt: syncedAt,
  playlists: [running, party],
  likedTracks: [getLucky, giveLifeBack],
);

/// Contenu d'une bibliothèque en texte, pour comparer les listes qu'elle
/// porte élément par élément.
String describe(Library? library) => library == null
    ? 'none'
    : [
        library.syncedAt,
        for (final p in library.playlists)
          (p.id, p.title, p.trackCount, p.visibility, p.artwork?.uri),
        for (final t in library.likedTracks)
          (t.id, t.title, t.artists, t.album, t.duration, t.artwork?.uri),
      ].join('\n');

final PlaylistTrack luckyInPlaylist = PlaylistTrack(
  id: libraryIdOf(LibraryItemKind.track, '5NV6Rdv1a3I'),
  title: 'Get Lucky',
  artists: [daftPunk, pharrell],
  album: randomAccessMemories,
  duration: const Duration(minutes: 4, seconds: 8),
  artwork: art,
);

final PlaylistTrack giveInPlaylist = PlaylistTrack(
  id: libraryIdOf(LibraryItemKind.track, 'IluRBvnYMoY'),
  title: 'Give Life Back to Music',
);

/// Playlist ouverte type : « Pour courir » et deux titres.
/// Titre qui n'est dans aucune playlist d'exemple.
final PlaylistTrack newTrack = PlaylistTrack(
  id: libraryIdOf(LibraryItemKind.track, 'dQw4w9WgXcQ'),
  title: 'Never Gonna Give You Up',
  artists: const [Credit('Rick Astley')],
  duration: const Duration(seconds: 213),
);

/// [track] à la ligne [row] d'une playlist.
PlaylistTrack onRow(PlaylistTrack track, String row) =>
    track.onRow(libraryIdOf(LibraryItemKind.playlistRow, row));

final PlaylistDetails samplePlaylist = PlaylistDetails(
  playlist: running,
  description: 'Le dimanche',
  syncedAt: syncedAt,
  tracks: [luckyInPlaylist, giveInPlaylist],
);

/// Contenu d'une playlist en texte, pour comparer ses titres un à un.
String describePlaylist(PlaylistDetails? details) => details == null
    ? 'none'
    : [
        details.syncedAt,
        details.description,
        (
          details.playlist.id,
          details.playlist.title,
          details.playlist.trackCount,
          details.playlist.visibility,
          details.playlist.artwork?.uri,
        ),
        for (final t in details.tracks)
          (
            t.id,
            t.rowId,
            t.title,
            t.artists,
            t.album,
            t.duration,
            t.artwork?.uri,
          ),
      ].join('\n');

/// Album enregistré dans la bibliothèque (US-LIBRARY-03).
final SavedItem savedAlbum = SavedItem(
  id: libraryIdOf(LibraryItemKind.album, 'MPREb_bHfHGoy7vuv'),
  title: 'Random Access Memories',
  subtitle: 'Daft Punk',
  artwork: art,
  savedAt: syncedAt,
);

/// Artiste enregistré dans la bibliothèque (US-LIBRARY-03).
final SavedItem savedArtist = SavedItem(
  id: libraryIdOf(LibraryItemKind.artist, 'UC_kRDKYrUlrbtrSiyu5Tflg'),
  title: 'Daft Punk',
  savedAt: syncedAt.add(const Duration(minutes: 1)),
);
