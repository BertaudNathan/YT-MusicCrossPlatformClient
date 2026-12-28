import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Titre d'un album : un titre du catalogue, avec sa place dans l'album.
@immutable
final class AlbumTrack {
  const new({required this.track, this.number});

  /// Titre lisible ; sa pochette est celle de l'album.
  final TrackResult track;

  /// Numéro dans l'album, s'il est connu.
  final int? number;
}

/// Album ou single et ses titres disponibles, dans l'ordre (US-LIBRARY-05).
/// Les libellés viennent de YouTube Music et ne sont pas traduits.
@immutable
final class AlbumDetails {
  const new({
    required this.id,
    required this.title,
    this.artists = const [],
    this.year,
    this.explicit = false,
    this.artwork,
    this.tracks = const [],
  });

  final CatalogId id;
  final String title;

  /// Artistes de l'album, chacun ouvrant sa page quand il en a une.
  final List<Credit> artists;
  final int? year;
  final bool explicit;
  final ArtworkUrl? artwork;
  final List<AlbumTrack> tracks;
}

/// Artiste, ses titres les plus écoutés, ses albums et ses singles
/// (US-LIBRARY-05).
@immutable
final class ArtistDetails {
  const new({
    required this.id,
    required this.name,
    this.description,
    this.artwork,
    this.topTracks = const [],
    this.albums = const [],
    this.singles = const [],
  });

  final CatalogId id;
  final String name;

  /// Présentation, dans la langue demandée quand YouTube Music l'a.
  final String? description;
  final ArtworkUrl? artwork;
  final List<TrackResult> topTracks;
  final List<AlbumResult> albums;
  final List<AlbumResult> singles;
}

/// Pages d'un album et d'un artiste du catalogue ; implémentées dans
/// l'infrastructure.
///
/// Chaque page émet celle gardée sur l'appareil s'il y en a une, puis celle
/// du serveur quand elle a changé ; sans page gardée ni réseau, un échec.
abstract interface class CatalogPages {
  /// Album [id], libellés dans [languageCode] (`fr` ou `en`).
  Stream<Result<AlbumDetails, SearchFailure>> album(
    CatalogId id, {
    required String languageCode,
  });

  /// Artiste [id], libellés dans [languageCode] (`fr` ou `en`).
  Stream<Result<ArtistDetails, SearchFailure>> artist(
    CatalogId id, {
    required String languageCode,
  });
}
