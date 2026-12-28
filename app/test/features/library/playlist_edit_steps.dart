import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';

/// Une modification à la fois, pour les tests.
extension PlaylistEditSteps on PlaylistEdits {
  Future<bool> add(LibraryPlaylist playlist, PlaylistTrack track) async =>
      await addAll(playlist, [track]) > 0;

  Future<void> remove(
    LibraryPlaylist playlist,
    PlaylistTrack track, {
    int keep = 0,
  }) => arrange([
    PlaylistRemoval(
      id: playlist.id,
      title: playlist.title,
      track: track,
      keep: keep,
    ),
  ]);

  Future<void> move(
    LibraryPlaylist playlist,
    PlaylistTrack track, {
    required PlaylistRow? after,
  }) => arrange([
    PlaylistMove(
      id: playlist.id,
      title: playlist.title,
      track: track,
      after: after,
    ),
  ]);
}

/// Une note à la fois, pour les tests.
extension TrackRatingSteps on TrackRatings {
  Future<void> rate(TrackRating rating) => rateAll([rating]);
}
