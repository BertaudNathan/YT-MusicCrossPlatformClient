import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';

/// Qui peut voir une playlist sur YouTube.
enum PlaylistVisibility { public, unlisted, private }

/// Playlist créée ou enregistrée par l'utilisateur (US-LIBRARY-01). Les
/// libellés viennent de YouTube et ne sont pas traduits.
@immutable
final class LibraryPlaylist {
  const new({
    required this.id,
    required this.title,
    required this.trackCount,
    required this.visibility,
    this.artwork,
  });

  final LibraryId id;
  final String title;

  /// Nombre de titres annoncé par YouTube.
  final int trackCount;
  final PlaylistVisibility visibility;
  final ArtworkUrl? artwork;
}

/// Titre aimé, lisible. Ses artistes et son album ouvrent leur page quand
/// YouTube Music les connaît (ADR 0027).
@immutable
final class LikedTrack {
  const new({
    required this.id,
    required this.title,
    this.artists = const [],
    this.album,
    this.duration,
    this.artwork,
  });

  final LibraryId id;
  final String title;
  final List<Credit> artists;

  /// `null` pour un clip, ou tant que YouTube Music ne le connaît pas.
  final Credit? album;
  final Duration? duration;
  final ArtworkUrl? artwork;
}

/// Bibliothèque du compte telle qu'à sa dernière synchronisation
/// (US-OFFLINE-01) : playlists et titres aimés, du plus récent au plus
/// ancien.
@immutable
final class Library {
  const new({
    required this.syncedAt,
    this.playlists = const [],
    this.likedTracks = const [],
  });

  final List<LibraryPlaylist> playlists;
  final List<LikedTrack> likedTracks;

  /// Fin de la dernière synchronisation réussie, en UTC.
  final DateTime syncedAt;
}
