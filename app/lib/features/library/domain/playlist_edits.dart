import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';

/// Genres de modification de la file d'envoi : modifier une playlist, la
/// supprimer.
const playlistUpdateOperation = 'playlist.update';
const playlistDeletionOperation = 'playlist.delete';

/// Playlist du compte modifiée ou supprimée sur l'appareil (US-PLAYLIST-04),
/// pas encore envoyée.
@immutable
sealed class PlaylistEdit {
  const new({required this.id});

  final LibraryId id;
}

/// Ce que devient la playlist ; sans image, la sienne ne change pas.
final class PlaylistUpdate extends PlaylistEdit {
  const new({required super.id, required this.draft});

  final PlaylistDraft draft;
}

/// La playlist est supprimée ; [title] la nomme jusqu'à l'envoi.
final class PlaylistDeletion extends PlaylistEdit {
  const new({required super.id, required this.title});

  final String title;
}

/// Modifications de playlists : appliquées tout de suite sur l'appareil,
/// même hors-ligne, puis envoyées au compte.
abstract interface class PlaylistEdits {
  Future<void> update(LibraryId id, PlaylistDraft draft);

  Future<void> delete(LibraryPlaylist playlist);

  /// Modifications pas encore envoyées ni refusées, dans l'ordre.
  Future<List<PlaylistEdit>> pending();
}

/// Bibliothèque avec les playlists modifiées depuis sa synchronisation.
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
    final edited = playlist._edited(edits);
    if (edited == null) return null;
    var description = this.description;
    for (final edit in edits) {
      if (edit is PlaylistUpdate && edit.id == playlist.id) {
        description = edit.draft.description.value;
      }
    }
    return PlaylistDetails(
      playlist: edited,
      syncedAt: syncedAt,
      description: description,
      tracks: tracks,
    );
  }
}

extension on LibraryPlaylist {
  LibraryPlaylist? _edited(Iterable<PlaylistEdit> edits) {
    var playlist = this;
    for (final edit in edits.where((edit) => edit.id == id)) {
      switch (edit) {
        case PlaylistDeletion():
          return null;
        case PlaylistUpdate(:final draft):
          playlist = LibraryPlaylist(
            id: id,
            title: draft.title.value,
            trackCount: trackCount,
            visibility: draft.visibility,
            artwork: artwork,
          );
      }
    }
    return playlist;
  }
}
