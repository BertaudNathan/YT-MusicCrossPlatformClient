import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

/// Titre de la file tel que la bibliothèque le garde une fois aimé ; `null`
/// si son identifiant n'est pas celui d'un titre YouTube.
LikedTrack? likedTrackOf(QueuedTrack track) =>
    LibraryId.create(LibraryItemKind.track, track.id.value).fold(
      (id) => LikedTrack(
        id: id,
        title: track.title,
        artists: track.artists,
        duration: track.duration,
        artwork: ArtworkUrl.parse(track.artwork?.toString()),
      ),
      (_) => null,
    );
