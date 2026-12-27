import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

/// Cherche [query] dans le contenu gardé sur l'appareil (US-SEARCH-03) :
/// chaque mot, sans tenir compte de la casse ni des accents, dans le titre
/// ou les crédits. Les éléments dont le titre contient un mot viennent en
/// premier, chacun une seule fois, dans l'ordre de [content].
List<SearchResult> findLocally(
  Iterable<SearchResult> content,
  SearchQuery query,
  SearchFilter filter,
) {
  final words = _wordsOf(query.text);
  final seen = <CatalogId>{};
  final byTitle = <SearchResult>[];
  final byCredit = <SearchResult>[];
  for (final item in content) {
    if (!_kept(item, filter) || !seen.add(item.id)) continue;
    final title = _plain(item.title);
    final all = [title, ..._creditsOf(item).map(_plain)].join(' ');
    if (!words.every(all.contains)) continue;
    (words.any(title.contains) ? byTitle : byCredit).add(item);
  }
  return [...byTitle, ...byCredit];
}

bool _kept(SearchResult item, SearchFilter filter) => switch (filter) {
  SearchFilter.all => true,
  SearchFilter.songs => item is TrackResult && !item.isVideo,
  SearchFilter.videos => item is TrackResult && item.isVideo,
  SearchFilter.albums => item is AlbumResult,
  SearchFilter.artists => item is ArtistResult,
  SearchFilter.playlists => item is PlaylistResult,
};

Iterable<String> _creditsOf(SearchResult item) => switch (item) {
  TrackResult(:final artists, :final album) => [
    for (final artist in artists) artist.name,
    ?album?.name,
  ],
  AlbumResult(:final artists) => artists,
  PlaylistResult(:final author) => [?author],
  ArtistResult() => const [],
};

List<String> _wordsOf(String text) =>
    _plain(text)
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

/// Lettres latines accentuées et ligatures, ramenées à leur lettre de base.
const _bases = {
  'àáâãäåā': 'a',
  'çćč': 'c',
  'èéêëēė': 'e',
  'ìíîïī': 'i',
  'ñń': 'n',
  'òóôõöøō': 'o',
  'ùúûüū': 'u',
  'ýÿ': 'y',
  'šś': 's',
  'žźż': 'z',
};

final Map<String, String> _plainOf = {
  for (final MapEntry(key: letters, value: base) in _bases.entries)
    for (final letter in letters.split('')) letter: base,
  'œ': 'oe',
  'æ': 'ae',
  'ß': 'ss',
};

String _plain(String text) => text
    .toLowerCase()
    .split('')
    .map((letter) => _plainOf[letter] ?? letter)
    .join();
