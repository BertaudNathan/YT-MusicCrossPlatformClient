import 'package:ytmusic_client/features/player/domain/queued_track.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// File de lecture tirée des résultats : leurs titres et clips, dans
/// l'ordre, et la place de [chosen] dans cette file.
({List<QueuedTrack> tracks, int index}) queueFrom(
  List<SearchResult> results,
  TrackResult chosen,
) {
  final tracks = <QueuedTrack>[];
  var index = 0;
  for (final result in results) {
    if (result is! TrackResult) continue;
    final track = queuedTrackOf(result);
    if (track == null) continue;
    if (identical(result, chosen)) index = tracks.length;
    tracks.add(track);
  }
  return (tracks: tracks, index: index);
}

/// Titre à lire tiré de [result] ; `null` si son identifiant est invalide.
QueuedTrack? queuedTrackOf(TrackResult result) =>
    TrackId.create(result.id.value).fold(
      (id) => QueuedTrack(
        id: id,
        title: result.title,
        artists: result.artists,
        album: result.album,
        artwork: result.artwork?.uri,
        duration: result.duration,
      ),
      (_) => null,
    );
