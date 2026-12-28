import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/catalog_pages.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/infrastructure/http_catalog_pages.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_kept_catalog_pages.dart';

import '../../auth/application/auth_fakes.dart';
import '../application/search_fakes.dart';
import 'fake_server.dart';

final CatalogId _album = idOf(CatalogKind.album, 'MPREb_K8qWMWVqXGi');
final CatalogId _artist = idOf(CatalogKind.artist, 'UCRr1xG_2WIDs18a6cIiCxeA');

String _fixture(String name) =>
    File('test/fixtures/catalog/$name.json').readAsStringSync();

T _value<T>(Result<T, SearchFailure> result) =>
    result.fold((value) => value, (f) => throw StateError(f.code));

HttpCatalogPages _pagesOn(FakeServer server) =>
    HttpCatalogPages(dioOn(server), MemoryKeptCatalogPages(), FakeClock());

Future<Result<AlbumDetails, SearchFailure>> _openAlbum(FakeServer server) =>
    _pagesOn(server).album(_album, languageCode: 'fr').first;

void main() {
  group('HttpCatalogPages album', () {
    test('should ask the server for the album in the app language', () async {
      final server = FakeServer(200, _fixture('album_page'));

      await _openAlbum(server);

      final sent = server.requests.single;
      expect(sent.path, '/v1/albums/MPREb_K8qWMWVqXGi');
      expect(sent.headers['Accept-Language'], 'fr');
    });

    test('should read the album and its valid tracks in order', () async {
      final album = _value(
        await _openAlbum(FakeServer(200, _fixture('album_page'))),
      );

      expect(album.id, _album);
      expect((album.title, album.year), ('Random Access Memories', 2013));
      expect(
        [for (final a in album.artists) (a.name, a.pageId)],
        [('Daft Punk', _artist.value)],
      );
      expect(
        [for (final t in album.tracks) t.track.title],
        ['Give Life Back to Music', 'Get Lucky'],
      );
      expect([for (final t in album.tracks) t.number], [1, null]);
    });

    test('should give each track the album title and artwork', () async {
      final album = _value(
        await _openAlbum(FakeServer(200, _fixture('album_page'))),
      );
      final getLucky = album.tracks.last.track;

      expect(
        getLucky.album,
        Credit('Random Access Memories', pageId: _album.value),
      );
      expect(getLucky.artwork, album.artwork);
      expect(
        getLucky.artists,
        album.artists,
        reason: 'album artists when none',
      );
      expect(
        (getLucky.explicit, getLucky.duration),
        (true, const Duration(seconds: 369)),
      );
    });
  });

  group('HttpCatalogPages artist', () {
    test(
      'should read the artist, its top tracks, albums and singles',
      () async {
        final server = FakeServer(200, _fixture('artist_page'));

        final artist = _value(
          await _pagesOn(server).artist(_artist, languageCode: 'en').first,
        );

        expect(
          server.requests.single.path,
          '/v1/artists/UCRr1xG_2WIDs18a6cIiCxeA',
        );
        expect(
          (artist.name, artist.description),
          ('Daft Punk', 'Duo français de musique électronique.'),
        );
        expect([for (final t in artist.topTracks) t.title], ['Instant Crush']);
        expect(
          [for (final a in artist.albums) a.title],
          ['Random Access Memories'],
        );
        expect([for (final s in artist.singles) s.title], ['GLBTM']);
      },
    );
  });

  group('HttpCatalogPages failures', () {
    for (final (label, server, failure) in [
      ('the page is unknown', FakeServer(404), SearchFailure.notFound),
      (
        'the connection fails',
        FakeServer.failing(DioExceptionType.connectionError),
        SearchFailure.offline,
      ),
      ('the token is refused', FakeServer(401), SearchFailure.signedOut),
      ('YouTube Music is down', FakeServer(502), SearchFailure.unavailable),
      ('the answer has no title', FakeServer(200), SearchFailure.unexpected),
    ]) {
      test('should report ${failure.code} when $label', () async {
        expect((await _openAlbum(server)).fold((_) => null, (f) => f), failure);
      });
    }
  });

  group('HttpCatalogPages kept pages', () {
    late FakeServer server;
    late MemoryKeptCatalogPages kept;
    late FakeClock clock;

    setUp(() {
      server = FakeServer(200, _fixture('album_page'));
      kept = MemoryKeptCatalogPages();
      clock = FakeClock();
    });

    Future<List<String>> titles({String language = 'fr'}) async => [
      for (final shown in await HttpCatalogPages(
        dioOn(server),
        kept,
        clock,
      ).album(_album, languageCode: language).toList())
        shown.fold((album) => album.title, (failure) => failure.code),
    ];

    test(
      'should show a page opened within the hour without the server',
      () async {
        await titles();
        clock.current = clock.current.add(const Duration(minutes: 59));

        expect(await titles(), ['Random Access Memories']);
        expect(server.requests, hasLength(1));
      },
    );

    test('should show the kept page, then the new one after an hour', () async {
      await titles();
      server.body = server.body.replaceFirst(
        '"title": "Random Access Memories"',
        '"title": "RAM (Deluxe)"',
      );
      clock.current = clock.current.add(const Duration(minutes: 61));

      expect(await titles(), ['Random Access Memories', 'RAM (Deluxe)']);
      expect(await titles(), ['RAM (Deluxe)']);
    });

    test('should not show again a page that did not change', () async {
      await titles();
      clock.current = clock.current.add(const Duration(minutes: 61));

      expect(await titles(), ['Random Access Memories']);
      clock.current = clock.current.add(const Duration(minutes: 30));
      await titles();

      expect(server.requests, hasLength(2), reason: 'checked again for 1 h');
    });

    test('should keep showing the kept page without network', () async {
      await titles();
      server.error = DioExceptionType.connectionError;
      clock.current = clock.current.add(const Duration(hours: 3));

      expect(await titles(), ['Random Access Memories']);
    });

    test('should keep a page per language', () async {
      await titles();

      await titles(language: 'en');

      expect(server.requests, hasLength(2));
    });
  });
}
