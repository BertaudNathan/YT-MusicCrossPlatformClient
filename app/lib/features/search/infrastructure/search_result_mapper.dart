import 'package:ytmusic_client/features/search/domain/artwork_url.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

// Corps de `GET /v1/search` (`SearchResults`, docs/api/openapi.json), validé à
// la frontière : un résultat invalide ou d'un genre inconnu est ignoré, pour
// qu'un ajout compatible du contrat ne casse pas l'app.

/// Résultats lus dans [body], ou `null` si le corps n'a pas la forme promise.
List<SearchResult>? searchResultsFrom(Object? body) {
  if (body case {'results': final List<Object?> items}) {
    return [
      for (final item in items)
        if (item case final Map<String, Object?> json) ?_result(json),
    ];
  }
  return null;
}

SearchResult? _result(Map<String, Object?> json) => switch (json) {
  {'kind': 'track', 'videoId': final String id, 'title': final String title} =>
    _track(json, _id(CatalogKind.track, id), title),
  {'kind': 'album', 'albumId': final String id, 'title': final String title} =>
    _album(json, _id(CatalogKind.album, id), title),
  {'kind': 'artist', 'artistId': final String id, 'name': final String name} =>
    _artist(json, _id(CatalogKind.artist, id), name),
  {
    'kind': 'playlist',
    'playlistId': final String id,
    'title': final String title,
  } =>
    _playlist(json, _id(CatalogKind.playlist, id), title),
  _ => null,
};

CatalogId? _id(CatalogKind kind, String raw) =>
    CatalogId.create(kind, raw).fold((id) => id, (_) => null);

TrackResult? _track(Map<String, Object?> json, CatalogId? id, String title) {
  if (id == null) return null;
  final seconds = json['durationSeconds'];
  return TrackResult(
    id: id,
    title: title,
    isVideo: json['type'] == 'video',
    artists: _artists(json['artists']),
    albumTitle: _text(json['albumTitle']),
    duration: seconds is int && seconds >= 0
        ? Duration(seconds: seconds)
        : null,
    explicit: json['explicit'] == true,
    artwork: _artwork(json),
  );
}

AlbumResult? _album(Map<String, Object?> json, CatalogId? id, String title) {
  if (id == null) return null;
  final year = json['year'];
  return AlbumResult(
    id: id,
    title: title,
    artists: _artists(json['artists']),
    year: year is int && year >= 0 ? year : null,
    explicit: json['explicit'] == true,
    artwork: _artwork(json),
  );
}

ArtistResult? _artist(Map<String, Object?> json, CatalogId? id, String name) =>
    id == null
    ? null
    : ArtistResult(id: id, title: name, artwork: _artwork(json));

PlaylistResult? _playlist(
  Map<String, Object?> json,
  CatalogId? id,
  String title,
) => id == null
    ? null
    : PlaylistResult(
        id: id,
        title: title,
        author: _text(json['author']),
        artwork: _artwork(json),
      );

List<String> _artists(Object? raw) => [
  if (raw is List<Object?>)
    for (final credit in raw)
      if (credit case {'name': final String name} when name.isNotEmpty) name,
];

String? _text(Object? raw) => raw is String && raw.isNotEmpty ? raw : null;

ArtworkUrl? _artwork(Map<String, Object?> json) =>
    ArtworkUrl.parse(_text(json['artwork']));

/// [result] au format du contrat (`SearchResults`), pour le garder sur
/// l'appareil : relu ensuite par [searchResultsFrom], validé comme une
/// réponse du serveur.
Map<String, Object?> searchResultToJson(SearchResult result) => {
  ...switch (result) {
    TrackResult() => _trackJson(result),
    AlbumResult() => _albumJson(result),
    ArtistResult() => {'kind': 'artist', 'artistId': result.id.value},
    PlaylistResult() => {
      'kind': 'playlist',
      'playlistId': result.id.value,
      'title': result.title,
      'author': ?result.author,
    },
  },
  if (result is ArtistResult) 'name': result.title,
  'artwork': ?result.artwork?.uri.toString(),
};

Map<String, Object?> _trackJson(TrackResult track) => {
  'kind': 'track',
  'videoId': track.id.value,
  'title': track.title,
  'type': track.isVideo ? 'video' : 'song',
  'artists': _creditsOf(track.artists),
  'albumTitle': ?track.albumTitle,
  'durationSeconds': ?track.duration?.inSeconds,
  'explicit': track.explicit,
};

Map<String, Object?> _albumJson(AlbumResult album) => {
  'kind': 'album',
  'albumId': album.id.value,
  'title': album.title,
  'artists': _creditsOf(album.artists),
  'year': ?album.year,
  'explicit': album.explicit,
};

List<Map<String, String>> _creditsOf(List<String> names) => [
  for (final name in names) {'name': name},
];
