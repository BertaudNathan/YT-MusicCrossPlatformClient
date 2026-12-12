import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/http_catalog_search.dart';

final class _SessionFailure extends Failure {
  const new() : super('session_expired');
}

/// Faux serveur : répond [status] avec [body], coupe la connexion, ou refuse
/// la requête avant envoi comme le fait l'intercepteur sans jeton.
final class _Server implements HttpClientAdapter {
  new(this.status, [this.body = '{}']) : error = null;

  new failing(this.error) : status = 0, body = '';

  final int status;
  final String body;
  final Object? error;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (error case final DioExceptionType type) {
      throw DioException(requestOptions: options, type: type);
    }
    if (error case final Failure failure) {
      throw DioException(requestOptions: options, error: failure);
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final SearchQuery _query = SearchQuery.create(' daft punk ')
    .fold((q) => q, (_) => null)!;

Future<Result<List<SearchResult>, SearchFailure>> _search(
  _Server server, {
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
      final server = _Server(200, _fixture);

      await _search(server, filter: SearchFilter.albums);

      final sent = server.requests.single;
      expect(sent.path, '/v1/search');
      expect(sent.queryParameters, {'q': 'daft punk', 'filter': 'albums'});
      expect(sent.headers['Accept-Language'], 'fr');
    });
  });

  group('HttpCatalogSearch results', () {
    test('should keep the order and skip what it cannot show', () async {
      final results = _results(await _search(_Server(200, _fixture)));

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
      final results = _results(await _search(_Server(200, _fixture)));
      final track = results[1] as TrackResult;

      expect(track.id.kind, CatalogKind.track);
      expect(track.id.value, 'khnokW3Mw24');
      expect(track.isVideo, isFalse);
      expect(track.artists, ['Daft Punk', 'Julian Casablancas']);
      expect(track.albumTitle, 'Random Access Memories');
      expect(track.duration, const Duration(seconds: 338));
      expect(track.artwork?.uri.host, 'i.ytimg.com');
    });

    test('should show a video without its foreign artwork', () async {
      final results = _results(await _search(_Server(200, _fixture)));
      final video = results[2] as TrackResult;

      expect(
        (video.isVideo, video.explicit, video.artwork),
        (true, true, null),
      );
      expect(video.duration, isNull);
    });

    test('should read albums and playlists', () async {
      final results = _results(await _search(_Server(200, _fixture)));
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

      expect(_results(await _search(_Server(200, body))), isEmpty);
    });
  });

  group('HttpCatalogSearch failures', () {
    for (final (label, server, failure) in [
      (
        'the connection fails',
        _Server.failing(DioExceptionType.connectionError),
        SearchFailure.offline,
      ),
      (
        'the server is too slow',
        _Server.failing(DioExceptionType.receiveTimeout),
        SearchFailure.offline,
      ),
      (
        'the session has no valid token',
        _Server.failing(const _SessionFailure()),
        SearchFailure.signedOut,
      ),
      ('the token is refused', _Server(401), SearchFailure.signedOut),
      ('YouTube Music is down', _Server(502), SearchFailure.unavailable),
      ('sign-in is not configured', _Server(503), SearchFailure.unavailable),
      ('the server fails', _Server(500), SearchFailure.unexpected),
      ('the query is refused', _Server(422), SearchFailure.unexpected),
      (
        'the answer is not JSON',
        _Server(200, '<html>'),
        SearchFailure.unexpected,
      ),
      ('the answer has no results', _Server(200), SearchFailure.unexpected),
    ]) {
      test('should report ${failure.code} when $label', () async {
        expect(_failure(await _search(server)), failure);
      });
    }
  });

  group('HttpCatalogSearch suggestions', () {
    test('should ask the server with the text and language', () async {
      final server = _Server(200, _suggestions(['daft punk']));

      await _suggest(server);

      final sent = server.requests.single;
      expect(sent.path, '/v1/search/suggestions');
      expect(sent.queryParameters, {'q': 'daft punk'});
      expect(sent.headers['Accept-Language'], 'fr');
    });

    test('should keep the valid suggestions in order', () async {
      final body = _suggestions(['daft punk', '', 42, 'daft punk get lucky']);

      final outcome = await _suggest(_Server(200, body));

      expect(outcome.fold((list) => [for (final q in list) q.text], (f) => f), [
        'daft punk',
        'daft punk get lucky',
      ]);
    });

    for (final (label, server, failure) in [
      (
        'the connection fails',
        _Server.failing(DioExceptionType.connectionError),
        SearchFailure.offline,
      ),
      ('YouTube Music is down', _Server(502), SearchFailure.unavailable),
      ('the answer has no list', _Server(200), SearchFailure.unexpected),
    ]) {
      test('should report ${failure.code} when $label', () async {
        expect((await _suggest(server)).fold((_) => null, (f) => f), failure);
      });
    }
  });
}

String _suggestions(List<Object?> suggestions) =>
    jsonEncode({'query': 'daft', 'suggestions': suggestions});

Future<Result<List<SearchQuery>, SearchFailure>> _suggest(_Server server) =>
    HttpCatalogSearch(
      Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = server,
    ).suggest(_query, languageCode: 'fr');
