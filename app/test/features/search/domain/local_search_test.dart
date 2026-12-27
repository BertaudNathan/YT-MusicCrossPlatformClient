import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/local_search.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';

CatalogId _id(CatalogKind kind, String raw) =>
    CatalogId.create(kind, raw).fold((id) => id, (_) => throw StateError(raw));

SearchQuery _query(String raw) =>
    SearchQuery.create(raw).fold((q) => q, (_) => throw StateError(raw));

final _getLucky = TrackResult(
  id: _id(CatalogKind.track, 'aaaaaaaaaaa'),
  title: 'Get Lucky',
  isVideo: false,
  artists: const [Credit('Daft Punk'), Credit('Pharrell Williams')],
  album: const Credit('Random Access Memories'),
);
final _clip = TrackResult(
  id: _id(CatalogKind.track, 'bbbbbbbbbbb'),
  title: 'Lucky Star',
  isVideo: true,
  artists: const [Credit('Madonna')],
);
final _album = AlbumResult(
  id: _id(CatalogKind.album, 'MPREb_album'),
  title: 'Random Access Memories',
  artists: const ['Daft Punk'],
);
final _artist = ArtistResult(
  id: _id(CatalogKind.artist, 'UC${'a' * 22}'),
  title: 'Daft Punk',
);
final _playlist = PlaylistResult(
  id: _id(CatalogKind.playlist, 'PLsoiree'),
  title: 'Soirée été',
);

final List<SearchResult> _content = [
  _getLucky,
  _clip,
  _album,
  _artist,
  _playlist,
];

void main() {
  test('should find every word, in titles and credits, any case', () {
    expect(findLocally(_content, _query('daft LUCKY'), SearchFilter.all), [
      _getLucky,
    ]);
  });

  test('should ignore accents, typed or not', () {
    expect(findLocally(_content, _query('SOIREE ete'), SearchFilter.all), [
      _playlist,
    ]);
    expect(findLocally([_getLucky], _query('Pharréll'), SearchFilter.all), [
      _getLucky,
    ]);
  });

  test('should put title matches before credit matches', () {
    expect(findLocally(_content, _query('daft punk'), SearchFilter.all), [
      _artist,
      _getLucky,
      _album,
    ]);
  });

  test('should keep only the kind asked for', () {
    final lucky = _query('lucky');

    expect(findLocally(_content, lucky, SearchFilter.songs), [_getLucky]);
    expect(findLocally(_content, lucky, SearchFilter.videos), [_clip]);
    expect(findLocally(_content, _query('random'), SearchFilter.albums), [
      _album,
    ]);
    expect(findLocally(_content, _query('punk'), SearchFilter.artists), [
      _artist,
    ]);
    expect(findLocally(_content, _query('ete'), SearchFilter.playlists), [
      _playlist,
    ]);
  });

  test('should show an item found twice only once, where first found', () {
    final again = TrackResult(
      id: _getLucky.id,
      title: 'Get Lucky',
      isVideo: false,
    );

    expect(
      findLocally([_getLucky, _clip, again], _query('lucky'), SearchFilter.all),
      [_getLucky, _clip],
    );
  });

  test('should find nothing when a word is nowhere', () {
    expect(
      findLocally(_content, _query('daft madonna'), SearchFilter.all),
      isEmpty,
    );
  });
}
