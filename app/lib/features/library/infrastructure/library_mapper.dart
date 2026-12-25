import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';

// Corps de `GET /v1/library` (`Library`) et de `GET /v1/playlists/{id}`
// (`PlaylistPage`), docs/api/openapi.json, validés à la frontière : un
// élément invalide est ignoré, pas le reste.

/// Bibliothèque lue dans [body], synchronisée à [syncedAt], ou `null` si le
/// corps n'a pas la forme promise.
Library? libraryFrom(Object? body, {required DateTime syncedAt}) {
  if (body case {
    'playlists': final List<Object?> playlists,
    'likedTracks': final List<Object?> liked,
  }) {
    return Library(
      syncedAt: syncedAt,
      playlists: [for (final raw in playlists) ?libraryPlaylistFrom(raw)],
      likedTracks: [
        for (final raw in liked)
          if (accountTrackFrom(raw) case final track?)
            LikedTrack(
              id: track.id,
              title: track.title,
              artists: track.artists,
              duration: track.duration,
              artwork: track.artwork,
            ),
      ],
    );
  }
  return null;
}

/// Playlist lue dans [body], synchronisée à [syncedAt], ou `null` si le
/// corps n'a pas la forme promise.
PlaylistDetails? playlistDetailsFrom(
  Object? body, {
  required DateTime syncedAt,
}) {
  final playlist = libraryPlaylistFrom(body);
  if (playlist == null) return null;
  if (body case {'tracks': final List<Object?> tracks}) {
    return PlaylistDetails(
      playlist: playlist,
      syncedAt: syncedAt,
      description: switch (body['description']) {
        final String description => description,
        _ => null,
      },
      tracks: [
        for (final raw in tracks) ?playlistTrackOf(accountTrackFrom(raw)),
      ],
    );
  }
  return null;
}

/// Titre de playlist tiré de [track], s'il est valide.
PlaylistTrack? playlistTrackOf(AccountTrackFields? track) => track == null
    ? null
    : PlaylistTrack(
        id: track.id,
        title: track.title,
        artists: track.artists,
        duration: track.duration,
        artwork: track.artwork,
      );
