import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

// Corps de `GET /v1/search` (`SearchResults`, docs/api/openapi.json), validé à
// la frontière : un résultat invalide ou d'un genre inconnu est ignoré, pour
// qu'un ajout compatible du contrat ne casse pas l'app.

/// Résultats lus dans [body], ou `null` si le corps n'a pas la forme promise.
List<SearchResult>? searchResultsFrom(Object? body) {
  if (body case {'results': final List<Object?> items}) {
    return [for (final item in items) ?catalogResultFrom(item)];
  }
  return null;
}

/// Élément du catalogue lu dans [raw] (`TrackResult`, `AlbumResult`…), ou
/// `null` s'il est invalide ou d'un genre inconnu.
SearchResult? catalogResultFrom(Object? raw) =>
    raw is Map<String, Object?> ? _result(raw) : null;

SearchResult? _result(Map<String, Object?> json) => switch (json) {
  {'kind': 'track', 'videoId': final String id, 'title': final String title} =>
    _track(json, idFrom(CatalogKind.track, id), title),
  {'kind': 'album', 'albumId': final String id, 'title': final String title} =>
    _album(json, idFrom(CatalogKind.album, id), title),
  {'kind': 'artist', 'artistId': final String id, 'name': final String name} =>
    _artist(json, idFrom(CatalogKind.artist, id), name),
  {
    'kind': 'playlist',
    'playlistId': final String id,
    'title': final String title,
  } =>
    _playlist(json, idFrom(CatalogKind.playlist, id), title),
  _ => null,
};

/// Identifiant valide de genre [kind], ou `null`.
CatalogId? idFrom(CatalogKind kind, String raw) =>
    CatalogId.create(kind, raw).fold((id) => id, (_) => null);

TrackResult? _track(Map<String, Object?> json, CatalogId? id, String title) {
  if (id == null) return null;
  final seconds = json['durationSeconds'];
  return TrackResult(
    id: id,
    title: title,
    isVideo: json['type'] == 'video',
    artists: creditsFrom(json['artists']),
    album: albumCreditFrom(json),
    duration: seconds is int && seconds >= 0
        ? Duration(seconds: seconds)
        : null,
    explicit: json['explicit'] == true,
    artwork: artworkFrom(json),
  );
}

AlbumResult? _album(Map<String, Object?> json, CatalogId? id, String title) {
  if (id == null) return null;
  final year = json['year'];
  return AlbumResult(
    id: id,
    title: title,
    artists: artistNamesFrom(json['artists']),
    year: year is int && year >= 0 ? year : null,
    explicit: json['explicit'] == true,
    artwork: artworkFrom(json),
  );
}

ArtistResult? _artist(Map<String, Object?> json, CatalogId? id, String name) =>
    id == null
    ? null
    : ArtistResult(id: id, title: name, artwork: artworkFrom(json));

PlaylistResult? _playlist(
  Map<String, Object?> json,
  CatalogId? id,
  String title,
) => id == null
    ? null
    : PlaylistResult(
        id: id,
        title: title,
        author: textFrom(json['author']),
        artwork: artworkFrom(json),
      );

/// Album d'un titre (`albumTitle`, `albumId`) : son titre, et sa page si son
/// identifiant est valide.
Credit? albumCreditFrom(Map<Object?, Object?> json) {
  final title = textFrom(json['albumTitle']);
  if (title == null) return null;
  final id = json['albumId'];
  return Credit(
    title,
    pageId: id is String ? idFrom(CatalogKind.album, id)?.value : null,
  );
}

/// Artistes crédités dans [raw] (`ArtistCredit[]`), chacun avec sa page si
/// son identifiant est valide.
List<Credit> creditsFrom(Object? raw) => [
  if (raw is List<Object?>)
    for (final credit in raw)
      if (credit case {'name': final String name} when name.isNotEmpty)
        Credit(
          name,
          pageId: _artistIdOf(credit['artistId']),
          artwork: ArtworkUrl.parse(textFrom(credit['artwork'])),
        ),
];

String? _artistIdOf(Object? raw) =>
    raw is String ? idFrom(CatalogKind.artist, raw)?.value : null;

/// Noms des artistes crédités dans [raw] (`ArtistCredit[]`).
List<String> artistNamesFrom(Object? raw) => [
  if (raw is List<Object?>)
    for (final credit in raw)
      if (credit case {'name': final String name} when name.isNotEmpty) name,
];

/// Texte non vide, ou `null`.
String? textFrom(Object? raw) => raw is String && raw.isNotEmpty ? raw : null;

/// Pochette sûre de [json], ou `null`.
ArtworkUrl? artworkFrom(Map<String, Object?> json) =>
    ArtworkUrl.parse(textFrom(json['artwork']));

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
  'artists': [
    for (final artist in track.artists)
      {'name': artist.name, 'artistId': ?artist.pageId},
  ],
  'albumTitle': ?track.album?.name,
  'albumId': ?track.album?.pageId,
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
