import 'dart:convert';

import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';

/// Ajout de [track] à la playlist nommée [playlist], pour la file d'envoi :
/// de quoi le montrer avant son envoi.
String additionPayload(String playlist, PlaylistTrack track) => jsonEncode({
  'playlist': playlist,
  'track': accountTrackJson((
    id: track.id,
    title: track.title,
    artists: track.artists,
    duration: track.duration,
    artwork: track.artwork,
  )),
});

/// Ajout à la playlist [id] relu dans la file, revalidé comme toute entrée
/// externe ; `null` s'il est illisible.
PlaylistAddition? playlistAdditionOf(LibraryId id, String payload) {
  final Object? decoded;
  try {
    decoded = jsonDecode(payload);
  } on FormatException {
    return null;
  }
  if (decoded case {'playlist': final String title, 'track': final raw?}) {
    final fields = accountTrackFrom(raw);
    if (fields == null) return null;
    return PlaylistAddition(
      id: id,
      title: title,
      track: PlaylistTrack(
        id: fields.id,
        title: fields.title,
        artists: fields.artists,
        duration: fields.duration,
        artwork: fields.artwork,
      ),
    );
  }
  return null;
}
