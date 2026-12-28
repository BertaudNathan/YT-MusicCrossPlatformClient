import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';

/// Ligne d'une playlist : un titre, et l'identifiant de sa ligne s'il est
/// connu ; sans lui, la première copie du titre (ADR 0025).
typedef PlaylistRow = ({LibraryId track, LibraryId? id});

/// Vrai si les deux peuvent désigner la même ligne.
bool sameRow(PlaylistRow a, PlaylistRow b) =>
    a.track == b.track && (a.id == null || b.id == null || a.id == b.id);

/// Titre d'une playlist, lisible ; comme pour un titre aimé, ses artistes et
/// son album ouvrent leur page quand YouTube Music les connaît (ADR 0027).
@immutable
final class PlaylistTrack {
  const new({
    required this.id,
    required this.title,
    this.artists = const [],
    this.album,
    this.duration,
    this.artwork,
    this.rowId,
  });

  final LibraryId id;

  /// `null` tant que YouTube ne l'a pas donné : titre ajouté sur l'appareil
  /// depuis la dernière synchronisation.
  final LibraryId? rowId;
  final String title;
  final List<Credit> artists;

  /// `null` pour un clip, ou tant que YouTube Music ne le connaît pas.
  final Credit? album;
  final Duration? duration;
  final ArtworkUrl? artwork;

  PlaylistRow get row => (track: id, id: rowId);

  /// Le même titre à la ligne [rowId].
  PlaylistTrack onRow(LibraryId? rowId) => PlaylistTrack(
    id: id,
    title: title,
    artists: artists,
    album: album,
    duration: duration,
    artwork: artwork,
    rowId: rowId,
  );
}

/// Playlist ouverte (US-PLAYLIST-06) telle qu'à sa dernière
/// synchronisation : sa description et ses titres lisibles, dans son ordre.
@immutable
final class PlaylistDetails {
  const new({
    required this.playlist,
    required this.syncedAt,
    this.description,
    this.tracks = const [],
  });

  /// La même playlist, avec [tracks].
  PlaylistDetails withTracks(List<PlaylistTrack> tracks) => PlaylistDetails(
    playlist: playlist,
    syncedAt: syncedAt,
    description: description,
    tracks: tracks,
  );

  final LibraryPlaylist playlist;

  /// Vide si elle n'en a pas ; `null` si elle n'est pas connue (playlist
  /// synchronisée par une version précédente).
  final String? description;
  final List<PlaylistTrack> tracks;

  /// Fin de la dernière synchronisation réussie, en UTC.
  final DateTime syncedAt;

  /// Vrai si elle a été synchronisée depuis moins de [within] à [now], et que
  /// les copies d'un même titre s'y distinguent (elles ne l'étaient pas dans
  /// les versions précédentes).
  bool isRecent(DateTime now, {required Duration within}) {
    final age = now.difference(syncedAt);
    return !age.isNegative && age < within && !_hasUnknownCopies;
  }

  bool get _hasUnknownCopies {
    final seen = <LibraryId>{};
    final copied = {
      for (final track in tracks)
        if (!seen.add(track.id)) track.id,
    };
    return tracks.any((t) => t.rowId == null && copied.contains(t.id));
  }
}
