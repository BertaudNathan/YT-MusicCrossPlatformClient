import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/http_catalog_search.dart';

import 'fake_server.dart';

final SearchQuery _query = SearchQuery.create(' daft punk ')
    .fold((q) => q, (_) => null)!;

Future<Result<List<SearchResult>, SearchFailure>> _search(
  FakeServer server, {
  SearchFilter filter = SearchFilter.all,
}) => HttpCatalogSearch(
  Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = server,
).search(_query, filter, languageCode: 'fr');

List<SearchResult> _results(Result<List<SearchResult>, SearchFailure> r) =>
    r.fold((value) => value, (f) => throw StateError(f.code));

SearchFailure? _failure(Result<List<SearchResult>, SearchFailure> r) =>
    r.fold((_) => null, (f) => f);

String get _fixture =>
    File('test/fixtures/search/search_results.json').readAsStringSync();

void main() {
  group('HttpCatalogSearch request', () {
    test('should ask the server with the query, filter and language', () async {
      final server = FakeServer(200, _fixture);

      await _search(server, filter: SearchFilter.albums);

      final sent = server.requests.single;
      expect(sent.path, '/v1/search');
      expect(sent.queryParameters, {'q': 'daft punk', 'filter': 'albums'});
      expect(sent.headers['Accept-Language'], 'fr');
    });
  });

  group('HttpCatalogSearch results', () {
    test('should keep the order and skip what it cannot show', () async {
      final results = _results(await _search(FakeServer(200, _fixture)));

      expect(results.map((r) => r.runtimeType), [
        ArtistResult,
        TrackResult,
        TrackResult,
        AlbumResult,
        PlaylistResult,
      ]);
      expect(results.map((r) => r.title), [
        'Daft Punk',
        'Instant Crush',
        'Digital Love',
        'Random Access Memories',
        'daft punk',
      ]);
    });

    test('should read a track in full', () async {
      final results = _results(await _search(FakeServer(200, _fixture)));
      final track = results[1] as TrackResult;

      expect(track.id.kind, CatalogKind.track);
      expect(track.id.value, 'khnokW3Mw24');
      expect(track.isVideo, isFalse);
      expect(track.artists, const [
        Credit('Daft Punk', pageId: 'UCRr1xG_2WIDs18a6cIiCxeA'),
        Credit('Julian Casablancas'),
      ]);
      expect(
        track.album,
        const Credit('Random Access Memories', pageId: 'MPREb_K8qWMWVqXGi'),
      );
      expect(track.duration, const Duration(seconds: 338));
      expect(track.artwork?.uri.host, 'i.ytimg.com');
    });

    test('should show a video without its foreign artwork', () async {
      final results = _results(await _search(FakeServer(200, _fixture)));
      final video = results[2] as TrackResult;

      expect(
        (video.isVideo, video.explicit, video.artwork),
        (true, true, null),
      );
      expect(video.duration, isNull);
    });

    test('should read albums and playlists', () async {
      final results = _results(await _search(FakeServer(200, _fixture)));
      final album = results[3] as AlbumResult;
      final playlist = results[4] as PlaylistResult;

      expect(album.year, 2013);
      expect(album.artists, ['Daft Punk']);
      expect(playlist.author, 'Léa');
    });

    test('should accept no result', () async {
      final body = jsonEncode({
        'query': 'x',
        'filter': 'all',
        'results': <Object?>[],
      });

      expect(_results(await _search(FakeServer(200, body))), isEmpty);
    });
  });

  group('HttpCatalogSearch failures', () {
    for (final (label, server, failure) in [
      (
        'the connection fails',
        FakeServer.failing(DioExceptionType.connectionError),
        SearchFailure.offline,
      ),
      (
        'the server is too slow',
        FakeServer.failing(DioExceptionType.receiveTimeout),
        SearchFailure.offline,
      ),
      (
        'the session has no valid token',
        FakeServer.failing(const SessionFailure()),
        SearchFailure.signedOut,
      ),
      ('the token is refused', FakeServer(401), SearchFailure.signedOut),
      ('YouTube Music is down', FakeServer(502), SearchFailure.unavailable),
      ('sign-in is not configured', FakeServer(503), SearchFailure.unavailable),
      ('the server fails', FakeServer(500), SearchFailure.unexpected),
      ('the query is refused', FakeServer(422), SearchFailure.unexpected),
      (
        'the answer is not JSON',
        FakeServer(200, '<html>'),
        SearchFailure.unexpected,
      ),
      ('the answer has no results', FakeServer(200), SearchFailure.unexpected),
    ]) {
      test('should report ${failure.code} when $label', () async {
        expect(_failure(await _search(server)), failure);
      });
    }
  });

  group('HttpCatalogSearch suggestions', () {
    test('should ask the server with the text and language', () async {
      final server = FakeServer(200, _suggestions(['daft punk']));

      await _suggest(server);

      final sent = server.requests.single;
      expect(sent.path, '/v1/search/suggestions');
      expect(sent.queryParameters, {'q': 'daft punk'});
      expect(sent.headers['Accept-Language'], 'fr');
    });

    test('should keep the valid suggestions in order', () async {
      final body = _suggestions(['daft punk', '', 42, 'daft punk get lucky']);

      final outcome = await _suggest(FakeServer(200, body));

      expect(outcome.fold((list) => [for (final q in list) q.text], (f) => f), [
        'daft punk',
        'daft punk get lucky',
      ]);
    });

    for (final (label, server, failure) in [
      (
        'the connection fails',
        FakeServer.failing(DioExceptionType.connectionError),
        SearchFailure.offline,
      ),
      ('YouTube Music is down', FakeServer(502), SearchFailure.unavailable),
      ('the answer has no list', FakeServer(200), SearchFailure.unexpected),
    ]) {
      test('should report ${failure.code} when $label', () async {
        expect((await _suggest(server)).fold((_) => null, (f) => f), failure);
      });
    }
  });
}

String _suggestions(List<Object?> suggestions) =>
    jsonEncode({'query': 'daft', 'suggestions': suggestions});

Future<Result<List<SearchQuery>, SearchFailure>> _suggest(FakeServer server) =>
    HttpCatalogSearch(
      Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = server,
    ).suggest(_query, languageCode: 'fr');
