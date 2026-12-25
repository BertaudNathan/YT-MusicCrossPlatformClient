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

/// Ajoute un titre à une playlist du compte (US-PLAYLIST-02), de la même
/// façon ; faux si elle l'a déjà.
final class AddToPlaylist {
  const new(this._edits);

  final PlaylistEdits _edits;

  Future<bool> call(LibraryPlaylist playlist, PlaylistTrack track) =>
      _edits.add(playlist, track);
}

/// Retire un titre d'une playlist du compte (US-PLAYLIST-03), de la même
/// façon ; si sa ligne n'est pas connue, ses `keep` premières copies restent.
final class RemoveFromPlaylist {
  const new(this._edits);

  final PlaylistEdits _edits;

  Future<void> call(
    LibraryPlaylist playlist,
    PlaylistTrack track, {
    int keep = 0,
  }) => _edits.remove(playlist, track, keep: keep);
}

/// Place un titre d'une playlist du compte juste après un autre, ou au début
/// (US-PLAYLIST-03), de la même façon.
final class MoveInPlaylist {
  const new(this._edits);

  final PlaylistEdits _edits;

  Future<void> call(
    LibraryPlaylist playlist,
    PlaylistTrack track, {
    required PlaylistRow? after,
  }) => _edits.move(playlist, track, after: after);
}
