import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/http_radios.dart';
import 'package:ytmusic_client/features/search/infrastructure/search_result_mapper.dart';

import '../application/catalog_page_fakes.dart';
import '../application/radio_fakes.dart';
import '../application/search_fakes.dart';
import 'fake_server.dart';

final CatalogId _track = idOf(CatalogKind.track, '5NV6Rdv1a3I');

String _body(List<Object?> tracks) => jsonEncode({'tracks': tracks});

final List<Object?> _raw = [
  for (final track in sampleRadio) searchResultToJson(track),
];

Future<Result<List<TrackResult>, SearchFailure>> _ask(
  FakeServer server, [
  CatalogId? seed,
]) => HttpRadios(dioOn(server)).from(seed ?? _track, languageCode: 'fr');

SearchFailure? _failureOf(Result<Object, SearchFailure> result) =>
    result.fold((_) => null, (failure) => failure);

void main() {
  for (final (seed, path) in [
    (_track, '/v1/tracks/5NV6Rdv1a3I/radio'),
    (sampleArtistId, '/v1/artists/${sampleArtistId.value}/radio'),
  ]) {
    test('should ask for the radio at $path', () async {
      final server = FakeServer(200, _body(_raw));

      final radio = await _ask(server, seed);

      final sent = server.requests.single;
      expect(sent.path, path);
      expect(sent.headers['Accept-Language'], 'fr');
      expect(
        radio.fold((tracks) => [for (final t in tracks) t.title], (_) => null),
        ['Get Lucky', 'Lady'],
      );
    });
  }

  test('should skip what it cannot play', () async {
    final radio = await _ask(
      FakeServer(
        200,
        _body([
          {'kind': 'track', 'videoId': '../x', 'title': 'Bad'},
          {'kind': 'artist', 'artistId': sampleArtistId.value, 'name': 'X'},
          ..._raw,
        ]),
      ),
    );

    expect(radio.fold((tracks) => tracks.length, (_) => null), 2);
  });

  test('should have no radio for an album', () async {
    final server = FakeServer(200, _body(_raw));

    expect(
      _failureOf(await _ask(server, sampleAlbumId)),
      SearchFailure.notFound,
    );
    expect(server.requests, isEmpty);
  });

  test('should report an empty or unreadable radio', () async {
    expect(
      _failureOf(await _ask(FakeServer(200, _body([])))),
      SearchFailure.notFound,
    );
    expect(
      _failureOf(await _ask(FakeServer(200, '{"tracks": 1}'))),
      SearchFailure.unexpected,
    );
  });

  test('should tell why there is no radio', () async {
    expect(_failureOf(await _ask(FakeServer(404))), SearchFailure.notFound);
    expect(_failureOf(await _ask(FakeServer(502))), SearchFailure.unavailable);
    expect(
      _failureOf(
        await _ask(FakeServer.failing(DioExceptionType.connectionError)),
      ),
      SearchFailure.offline,
    );
  });
}
