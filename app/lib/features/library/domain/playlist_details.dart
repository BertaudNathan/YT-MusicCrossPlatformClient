import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';

/// Titre d'une playlist, lisible ; comme un titre aimé, YouTube ne donne ni
/// son album ni la page de son artiste.
@immutable
final class PlaylistTrack {
  const new({
    required this.id,
    required this.title,
    this.artists = const [],
    this.duration,
    this.artwork,
  });

  final LibraryId id;
  final String title;
  final List<Credit> artists;
  final Duration? duration;
  final ArtworkUrl? artwork;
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

  final LibraryPlaylist playlist;

  /// Vide si elle n'en a pas ; `null` si elle n'est pas connue (playlist
  /// synchronisée par une version précédente).
  final String? description;
  final List<PlaylistTrack> tracks;

  /// Fin de la dernière synchronisation réussie, en UTC.
  final DateTime syncedAt;
}
