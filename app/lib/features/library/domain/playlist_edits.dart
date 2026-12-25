import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';

/// Genres de modification de la file d'envoi : modifier une playlist, la
/// supprimer, y ajouter un titre, l'en retirer, l'y déplacer.
const playlistUpdateOperation = 'playlist.update';
const playlistDeletionOperation = 'playlist.delete';
const playlistAdditionOperation = 'playlist.add';
const playlistRemovalOperation = 'playlist.remove';
const playlistMoveOperation = 'playlist.move';

/// Playlist du compte modifiée ou supprimée (US-PLAYLIST-04), ou titre
/// ajouté (US-PLAYLIST-02), retiré ou déplacé (US-PLAYLIST-03), sur
/// l'appareil et pas encore envoyé.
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

/// Ce qui arrive à [track] dans la playlist nommée [title].
sealed class PlaylistTrackEdit extends PlaylistEdit {
  const new({required super.id, required this.title, required this.track});

  final String title;
  final PlaylistTrack track;
}

/// Le titre est ajouté à la fin, sauf s'il y est déjà.
final class PlaylistAddition extends PlaylistTrackEdit {
  const new({required super.id, required super.title, required super.track});
}

/// La ligne est retirée ; si elle n'est pas connue, toutes les copies du
/// titre sauf les [keep] premières.
final class PlaylistRemoval extends PlaylistTrackEdit {
  const new({
    required super.id,
    required super.title,
    required super.track,
    this.keep = 0,
  });

  final int keep;
}

/// Le titre est placé juste après [after], ou au début s'il est `null` :
/// une place dite ainsi reste juste si la playlist change entre-temps.
final class PlaylistMove extends PlaylistTrackEdit {
  const new({
    required super.id,
    required super.title,
    required super.track,
    required this.after,
  });

  final PlaylistRow? after;
}

/// Modifications de playlists : appliquées tout de suite sur l'appareil,
/// même hors-ligne, puis envoyées au compte.
abstract interface class PlaylistEdits {
  Future<void> update(LibraryId id, PlaylistDraft draft);

  Future<void> delete(LibraryPlaylist playlist);

  /// Ajoute [track] à [playlist] ; faux, sans rien faire, s'il est connu
  /// pour y être déjà.
  Future<bool> add(LibraryPlaylist playlist, PlaylistTrack track);

  /// Retire [track] de [playlist] ; si sa ligne n'est pas connue, toutes ses
  /// copies sauf les [keep] premières.
  Future<void> remove(
    LibraryPlaylist playlist,
    PlaylistTrack track, {
    int keep = 0,
  });

  /// Place [track] juste après [after] dans [playlist], ou au début.
  Future<void> move(
    LibraryPlaylist playlist,
    PlaylistTrack track, {
    required PlaylistRow? after,
  });

  /// Modifications pas encore envoyées ni refusées, dans l'ordre.
  Future<List<PlaylistEdit>> pending();
}
