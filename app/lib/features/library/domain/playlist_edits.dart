import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';

/// Genres de modification de la file d'envoi : modifier une playlist, la
/// supprimer, y ajouter un titre.
const playlistUpdateOperation = 'playlist.update';
const playlistDeletionOperation = 'playlist.delete';
const playlistAdditionOperation = 'playlist.add';

/// Playlist du compte modifiée ou supprimée (US-PLAYLIST-04), ou titre
/// ajouté (US-PLAYLIST-02), sur l'appareil et pas encore envoyé.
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

/// [track] est ajouté à la fin de la playlist nommée [title].
final class PlaylistAddition extends PlaylistEdit {
  const new({required super.id, required this.title, required this.track});

  final String title;
  final PlaylistTrack track;
}

/// Modifications de playlists : appliquées tout de suite sur l'appareil,
/// même hors-ligne, puis envoyées au compte.
abstract interface class PlaylistEdits {
  Future<void> update(LibraryId id, PlaylistDraft draft);

  Future<void> delete(LibraryPlaylist playlist);

  /// Ajoute [track] à [playlist] ; faux, sans rien faire, s'il est connu
  /// pour y être déjà.
  Future<bool> add(LibraryPlaylist playlist, PlaylistTrack track);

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
    final own = [
      for (final edit in edits)
        if (edit.id == playlist.id && !_hasAlready(edit)) edit,
    ];
    final edited = playlist._edited(own);
    if (edited == null) return null;
    var description = this.description;
    final tracks = [...this.tracks];
    for (final edit in own) {
      if (edit is PlaylistUpdate) description = edit.draft.description.value;
      if (edit is PlaylistAddition) tracks.add(edit.track);
    }
    return PlaylistDetails(
      playlist: edited,
      syncedAt: syncedAt,
      description: description,
      tracks: tracks,
    );
  }

  bool _hasAlready(PlaylistEdit edit) =>
      edit is PlaylistAddition &&
      tracks.any((track) => track.id == edit.track.id);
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
            trackCount: playlist.trackCount,
            visibility: draft.visibility,
            artwork: artwork,
          );
        case PlaylistAddition():
          playlist = LibraryPlaylist(
            id: id,
            title: playlist.title,
            trackCount: playlist.trackCount + 1,
            visibility: playlist.visibility,
            artwork: artwork,
          );
      }
    }
    return playlist;
  }
}
