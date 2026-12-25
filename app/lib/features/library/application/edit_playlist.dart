import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';

/// Modifie une playlist du compte (US-PLAYLIST-04) : tout de suite sur
/// l'appareil, même hors-ligne, puis envoyée au compte.
final class UpdatePlaylist {
  const new(this._edits);

  final PlaylistEdits _edits;

  Future<void> call(LibraryId id, PlaylistDraft draft) =>
      _edits.update(id, draft);
}

/// Supprime une playlist du compte (US-PLAYLIST-04), de la même façon.
final class DeletePlaylist {
  const new(this._edits);

  final PlaylistEdits _edits;

  Future<void> call(LibraryPlaylist playlist) => _edits.delete(playlist);
}

/// Ajoute des titres à une playlist du compte (US-PLAYLIST-02), de la même
/// façon ; renvoie le nombre de ceux qu'elle n'avait pas déjà.
final class AddToPlaylist {
  const new(this._edits);

  final PlaylistEdits _edits;

  Future<int> call(LibraryPlaylist playlist, List<PlaylistTrack> tracks) =>
      _edits.addAll(playlist, tracks);
}

/// Retire et déplace des titres d'une playlist du compte (US-PLAYLIST-03),
/// de la même façon.
final class ArrangePlaylist {
  const new(this._edits);

  final PlaylistEdits _edits;

  Future<void> call(List<PlaylistTrackEdit> edits) => _edits.arrange(edits);
}
