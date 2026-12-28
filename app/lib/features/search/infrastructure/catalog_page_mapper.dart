import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/search_result_mapper.dart';

// Corps `AlbumPage` et `ArtistPage` (docs/api/openapi.json), validés à la
// frontière : un titre ou un album invalide est écarté, la page gardée.

/// Album lu dans [body], ou `null` s'il n'a pas la forme promise.
AlbumDetails? albumDetailsFrom(Object? body, CatalogId id) {
  if (body case {'title': final String title} when title.isNotEmpty) {
    final json = body as Map<String, Object?>;
    final artists = creditsFrom(json['artists']);
    final album = AlbumDetails(
      id: id,
      title: title,
      artists: artists,
      year: _positive(json['year']),
      explicit: json['explicit'] == true,
      artwork: artworkFrom(json),
    );
    return album.copyWithTracks(_tracks(json['tracks'], album));
  }
  return null;
}

/// Artiste lu dans [body], ou `null` s'il n'a pas la forme promise.
ArtistDetails? artistDetailsFrom(Object? body, CatalogId id) {
  if (body case {'name': final String name} when name.isNotEmpty) {
    final json = body as Map<String, Object?>;
    return ArtistDetails(
      id: id,
      name: name,
      description: textFrom(json['description']),
      artwork: artworkFrom(json),
      topTracks: _results<TrackResult>(json['topTracks']),
      albums: _results<AlbumResult>(json['albums']),
      singles: _results<AlbumResult>(json['singles']),
    );
  }
  return null;
}

List<R> _results<R extends SearchResult>(Object? raw) => [
  if (raw is List<Object?>)
    for (final item in raw)
      if (catalogResultFrom(item) case final R result) result,
];

List<AlbumTrack> _tracks(Object? raw, AlbumDetails album) => [
  if (raw is List<Object?>)
    for (final item in raw)
      if (item case final Map<String, Object?> json) ?_track(json, album),
];

/// Titre de l'album : sa pochette, son titre et, sans crédit propre, ses
/// artistes.
AlbumTrack? _track(Map<String, Object?> json, AlbumDetails album) {
  if (json case {'videoId': final String raw, 'title': final String title}) {
    final id = idFrom(CatalogKind.track, raw);
    if (id == null || title.isEmpty) return null;
    final artists = creditsFrom(json['artists']);
    final seconds = _positive(json['durationSeconds']);
    return AlbumTrack(
      number: _positive(json['trackNumber']),
      track: TrackResult(
        id: id,
        title: title,
        isVideo: false,
        artists: artists.isEmpty ? album.artists : artists,
        album: Credit(album.title, pageId: album.id.value),
        duration: seconds == null ? null : Duration(seconds: seconds),
        explicit: json['explicit'] == true,
        artwork: album.artwork,
      ),
    );
  }
  return null;
}

int? _positive(Object? raw) => raw is int && raw >= 0 ? raw : null;

extension on AlbumDetails {
  AlbumDetails copyWithTracks(List<AlbumTrack> tracks) => AlbumDetails(
    id: id,
    title: title,
    artists: artists,
    year: year,
    explicit: explicit,
    artwork: artwork,
    tracks: tracks,
  );
}
