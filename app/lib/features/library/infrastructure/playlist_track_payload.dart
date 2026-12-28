import 'dart:convert';

import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';
import 'package:ytmusic_client/features/library/infrastructure/library_mapper.dart';

/// Ce qui arrive à un titre d'une playlist, pour la file d'envoi : de quoi
/// l'envoyer, et le montrer d'ici là.
String playlistTrackPayload(PlaylistTrackEdit edit) => jsonEncode({
  'playlist': edit.title,
  'track': {
    ...accountTrackJson((
      id: edit.track.id,
      title: edit.track.title,
      artists: edit.track.artists,
      album: edit.track.album,
      duration: edit.track.duration,
      artwork: edit.track.artwork,
    )),
    'itemId': edit.track.rowId?.value,
  },
  if (edit case PlaylistRemoval(:final keep)) 'keep': keep,
  if (edit case PlaylistMove(:final after)) 'after': playlistRowJson(after),
});

/// Ligne au format du contrat (`PlaylistRow`).
Map<String, Object?>? playlistRowJson(PlaylistRow? row) =>
    row == null ? null : {'videoId': row.track.value, 'itemId': ?row.id?.value};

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
    final track = playlistTrackFrom(fields);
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
          when after == null || _rowOf(after) != null =>
        PlaylistMove(id: id, title: title, track: track, after: _rowOf(after)),
      _ => null,
    };
  }
  return null;
}

PlaylistRow? _rowOf(Object? raw) {
  if (raw case {'videoId': final String videoId}) {
    final track = libraryIdOf(LibraryItemKind.track, videoId);
    if (track == null) return null;
    return (track: track, id: playlistRowIdOf(raw['itemId']));
  }
  return null;
}
