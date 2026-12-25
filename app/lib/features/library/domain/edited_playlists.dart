import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';

// Ce que deviennent la bibliothèque et une playlist ouverte une fois
// appliquées, dans l'ordre, les modifications pas encore envoyées.

/// Bibliothèque avec les playlists modifiées depuis sa synchronisation. Elle
/// ne connaît pas leurs titres : leur nombre suppose chaque ajout et chaque
/// retrait utile.
extension EditedLibrary on Library {
  Library edited(Iterable<PlaylistEdit> edits) => Library(
    syncedAt: syncedAt,
    playlists: [for (final playlist in playlists) ?playlist._edited(edits)],
    likedTracks: likedTracks,
  );
}

/// Playlist ouverte, modifiée depuis sa synchronisation.
extension EditedPlaylist on PlaylistDetails {
  /// Applique [edits] dans l'ordre ; `null` si la playlist est supprimée.
  PlaylistDetails? edited(Iterable<PlaylistEdit> edits) {
    PlaylistDetails? details = this;
    for (final edit in edits.where((edit) => edit.id == playlist.id)) {
      details = details?._after(edit);
    }
    return details;
  }

  PlaylistDetails? _after(PlaylistEdit edit) => switch (edit) {
    PlaylistDeletion() => null,
    PlaylistUpdate(:final draft) => PlaylistDetails(
      playlist: playlist._updated(edit),
      syncedAt: syncedAt,
      description: draft.description.value,
      tracks: tracks,
    ),
    PlaylistAddition(:final track) => _with(
      tracks.any((kept) => kept.id == track.id) ? tracks : [...tracks, track],
    ),
    PlaylistRemoval(:final track, :final keep) => _with(
      _without(track.row, keep),
    ),
    PlaylistMove(:final track, :final after) => _with(_moved(track.row, after)),
  };

  /// Les vidéos illisibles comptent dans la playlist sans être montrées :
  /// seule la différence change le nombre de titres.
  PlaylistDetails _with(List<PlaylistTrack> changed) => PlaylistDetails(
    playlist: playlist._counting(changed.length - tracks.length),
    syncedAt: syncedAt,
    description: description,
    tracks: changed,
  );

  List<PlaylistTrack> _without(PlaylistRow row, int keep) {
    var copies = 0;
    return [
      for (final track in tracks)
        if (row.id == null
            ? track.id != row.track || copies++ < keep
            : track.row != row)
          track,
    ];
  }

  List<PlaylistTrack> _moved(PlaylistRow row, PlaylistRow? after) {
    final source = tracks.indexWhere((track) => sameRow(track.row, row));
    if (source < 0) return tracks;
    final others = [...tracks]..removeAt(source);
    final anchor = after == null
        ? -1
        : others.indexWhere((track) => sameRow(track.row, after));
    if (after != null && anchor < 0) return tracks;
    return others..insert(anchor + 1, tracks[source]);
  }
}

extension on LibraryPlaylist {
  LibraryPlaylist? _edited(Iterable<PlaylistEdit> edits) {
    var playlist = this;
    for (final edit in edits.where((edit) => edit.id == id)) {
      switch (edit) {
        case PlaylistDeletion():
          return null;
        case PlaylistUpdate():
          playlist = playlist._updated(edit);
        case PlaylistAddition():
          playlist = playlist._counting(1);
        case PlaylistRemoval():
          playlist = playlist._counting(-1);
        case PlaylistMove():
          break;
      }
    }
    return playlist;
  }

  LibraryPlaylist _updated(PlaylistUpdate update) => LibraryPlaylist(
    id: id,
    title: update.draft.title.value,
    trackCount: trackCount,
    visibility: update.draft.visibility,
    artwork: artwork,
  );

  LibraryPlaylist _counting(int more) => LibraryPlaylist(
    id: id,
    title: title,
    trackCount: trackCount + more < 0 ? 0 : trackCount + more,
    visibility: visibility,
    artwork: artwork,
  );
}
