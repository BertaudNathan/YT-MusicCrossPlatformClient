import 'dart:convert';

import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';
import 'package:ytmusic_client/features/library/infrastructure/library_mapper.dart';

/// Ce qui arrive à un titre d'une playlist, pour la file d'envoi : de quoi
/// l'envoyer, et le montrer d'ici là.
String playlistTrackPayload(PlaylistTrackEdit edit) => jsonEncode({
  'playlist': edit.title,
  'track': accountTrackJson((
    id: edit.track.id,
    title: edit.track.title,
    artists: edit.track.artists,
    duration: edit.track.duration,
    artwork: edit.track.artwork,
  )),
  if (edit case PlaylistRemoval(:final keep)) 'keep': keep,
  if (edit case PlaylistMove(:final after)) 'after': after?.value,
});

/// Genre de modification de [edit] dans la file d'envoi.
String playlistTrackOperation(PlaylistTrackEdit edit) => switch (edit) {
  PlaylistAddition() => playlistAdditionOperation,
  PlaylistRemoval() => playlistRemovalOperation,
  PlaylistMove() => playlistMoveOperation,
};

/// Modification [operation] d'un titre de la playlist [id], relue dans la
/// file et revalidée comme toute entrée externe ; `null` si elle est
/// illisible ou d'un autre genre.
PlaylistTrackEdit? playlistTrackEditOf(
  LibraryId id,
  String operation,
  String payload,
) {
  final Object? raw;
  try {
    raw = jsonDecode(payload);
  } on FormatException {
    return null;
  }
  if (raw case {'playlist': final String title, 'track': final Object fields}) {
    final track = playlistTrackOf(accountTrackFrom(fields));
    if (track == null) return null;
    return switch ((operation, raw)) {
      (playlistAdditionOperation, _) => PlaylistAddition(
        id: id,
        title: title,
        track: track,
      ),
      (playlistRemovalOperation, {'keep': final int keep}) when keep >= 0 =>
        PlaylistRemoval(id: id, title: title, track: track, keep: keep),
      (playlistMoveOperation, {'after': final Object? after})
          when after == null || _trackId(after) != null =>
        PlaylistMove(
          id: id,
          title: title,
          track: track,
          after: _trackId(after),
        ),
      _ => null,
    };
  }
  return null;
}

LibraryId? _trackId(Object? raw) =>
    raw is String ? libraryIdOf(LibraryItemKind.track, raw) : null;
