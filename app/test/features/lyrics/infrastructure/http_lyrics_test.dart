import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/infrastructure/http_lyrics.dart';

import '../../search/infrastructure/fake_server.dart';
import '../lyrics_fakes.dart';

String _body(List<Object?> lines, {Object? source = 'Source: Example'}) =>
    jsonEncode({'lines': lines, 'source': source});

Map<String, Object?> _line(String text, [Object? start]) => {
  'text': text,
  'startMilliseconds': start,
};

Future<Result<Lyrics, LyricsFailure>> _ask(FakeServer server) =>
    HttpLyrics(dioOn(server)).of(lyricsIdOf('4D7u5KF7SP8'), languageCode: 'fr');

LyricsFailure? _failureOf(Result<Lyrics, LyricsFailure> result) =>
    result.fold((_) => null, (failure) => failure);

void main() {
  test('should ask for the lyrics in the language of the app', () async {
    final server = FakeServer(
      200,
      _body([_line('One'), _line(''), _line('Two')]),
    );

    final lyrics = (await _ask(server)).fold((value) => value, (_) => null);

    final sent = server.requests.single;
    expect(sent.path, '/v1/tracks/4D7u5KF7SP8/lyrics');
    expect(sent.headers['Accept-Language'], 'fr');
    expect([for (final line in lyrics!.lines) line.text], ['One', '', 'Two']);
    expect(lyrics.timed, isFalse);
    expect(lyrics.source, 'Source: Example');
  });

  test('should read when each line starts', () async {
    final body = _body([_line('One', 0), _line('Two', 1500)]);

    final lyrics = await _ask(FakeServer(200, body));

    expect(
      lyrics.fold((value) => [for (final l in value.lines) l.start], (_) => 0),
      [Duration.zero, const Duration(milliseconds: 1500)],
    );
  });

  test('should forget times that make no sense', () async {
    for (final starts in [
      [0, null],
      [20, 10],
      [-1, 10],
      ['0', 10],
    ]) {
      final body = _body([_line('One', starts[0]), _line('Two', starts[1])]);

      final lyrics = await _ask(FakeServer(200, body));

      expect(lyrics.fold((value) => value.timed, (_) => null), isFalse);
    }
  });

  test('should do without a source', () async {
    final body = _body([_line('One')], source: null);

    final lyrics = await _ask(FakeServer(200, body));

    expect(lyrics.fold((value) => value.source, (_) => 'none'), isNull);
  });

  test('should refuse lyrics that break the contract', () async {
    for (final body in [
      '[]',
      '{"lines": 1, "source": null}',
      _body([]),
      _body([
        {'text': 3},
      ]),
      _body([_line('One')], source: 3),
    ]) {
      expect(
        _failureOf(await _ask(FakeServer(200, body))),
        LyricsFailure.unexpected,
        reason: body,
      );
    }
  });

  test('should tell why there are no lyrics', () async {
    for (final (server, failure) in [
      (FakeServer(404), LyricsFailure.none),
      (FakeServer(401), LyricsFailure.signedOut),
      (FakeServer(502), LyricsFailure.unavailable),
      (FakeServer(503), LyricsFailure.unavailable),
      (FakeServer(500), LyricsFailure.unexpected),
      (FakeServer.failing(const SessionFailure()), LyricsFailure.signedOut),
      (
        FakeServer.failing(DioExceptionType.connectionError),
        LyricsFailure.offline,
      ),
      (
        FakeServer.failing(DioExceptionType.receiveTimeout),
        LyricsFailure.offline,
      ),
    ]) {
      expect(_failureOf(await _ask(server)), failure);
    }
  });
}
