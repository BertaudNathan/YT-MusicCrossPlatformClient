import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';

/// Un résultat de recherche dans le catalogue (US-SEARCH-01). Les libellés
/// viennent de YouTube Music et ne sont pas traduits (i18n.md).
@immutable
sealed class SearchResult {
  const new({required this.id, required this.title, this.artwork});

  /// Identifiant de l'élément, dont le genre dit quoi ouvrir.
  final CatalogId id;

  /// Titre du morceau, de l'album, de la playlist, ou nom de l'artiste.
  final String title;

  /// Pochette, absente si YouTube Music n'en donne pas de sûre.
  final ArtworkUrl? artwork;
}

/// Titre (`isVideo` faux) ou clip.
final class TrackResult extends SearchResult {
  const new({
    required super.id,
    required super.title,
    required this.isVideo,
    this.artists = const [],
    this.album,
    this.duration,
    this.explicit = false,
    super.artwork,
  });

  final bool isVideo;

  /// Artistes crédités, dans l'ordre.
  final List<Credit> artists;

  /// Album du titre, s'il est connu.
  final Credit? album;
  final Duration? duration;
  final bool explicit;
}

/// Album ou single.
final class AlbumResult extends SearchResult {
  const new({
    required super.id,
    required super.title,
    this.artists = const [],
    this.year,
    this.explicit = false,
    super.artwork,
  });

  final List<String> artists;
  final int? year;
  final bool explicit;
}

/// Artiste ; [title] est son nom.
final class ArtistResult extends SearchResult {
  const new({required super.id, required super.title, super.artwork});
}

/// Playlist publique.
final class PlaylistResult extends SearchResult {
  const new({
    required super.id,
    required super.title,
    this.author,
    super.artwork,
  });

  final String? author;
}
