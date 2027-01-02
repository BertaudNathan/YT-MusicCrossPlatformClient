import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';
import 'package:ytmusic_client/features/player/infrastructure/relay_stream_resolver.dart';

final class _Tokens implements AccessTokenSource {
  new(this._outcome);

  final Result<String, Failure> _outcome;

  @override
  Future<Result<String, Failure>> accessToken() async => _outcome;

  @override
  Future<Result<String, Failure>> renewAfterRejection(String rejected) async =>
      _outcome;
}

final class _SessionFailure extends Failure {
  const new() : super('session_network');
}

/// Faux serveur : répond [status] sans corps, avec [headers], ou coupe la
/// connexion.
final class _Server implements HttpClientAdapter {
  new([this.status = 200, this.headers = const {}]) : error = null;

  new failing(DioExceptionType this.error) : status = 0, headers = const {};

  final int status;
  final Map<String, List<String>> headers;
  final DioExceptionType? error;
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
    return ResponseBody.fromString('', status, headers: headers);
  }

  @override
  void close({bool force = false}) {}
}

final TrackId _track = TrackId.create('khnokW3Mw24')
    .fold((id) => id, (f) => throw StateError(f.code));

TrackId _other(String raw) =>
    TrackId.create(raw).fold((id) => id, (f) => throw StateError(f.code));

Future<Result<StreamSource, PlaybackFailure>> _resolve({
  _Server? server,
  Result<String, Failure> token = const Success('ya29.access'),
  bool mp4Only = false,
  String baseUrl = 'https://api.test',
  AudioQuality quality = AudioQuality.high,
}) {
  final dio = Dio(BaseOptions(baseUrl: baseUrl))
    ..httpClientAdapter = server ?? _Server();
  return RelayStreamResolver(
    _Tokens(token),
    dio,
    mp4Only: mp4Only,
    quality: () => quality,
  ).resolve(_track);
}

StreamSource _sourceOf(Result<StreamSource, PlaybackFailure> outcome) =>
    outcome.fold((s) => s, (f) => throw StateError(f.code));

PlaybackFailure? _failureOf(Result<StreamSource, PlaybackFailure> outcome) =>
    outcome.fold((_) => null, (f) => f);

void main() {
  test('should read the track from the server relay with the token', () async {
    final source = _sourceOf(await _resolve());

    expect(source.uri.toString(), 'https://api.test/v1/streams/khnokW3Mw24');
    expect(source.headers, {'Authorization': 'Bearer ya29.access'});
  });

  test('should prepare the track on the server before playing it', () async {
    final server = _Server();

    final source = _sourceOf(await _resolve(server: server));

    final request = server.requests.single;
    expect(request.method, 'HEAD');
    expect(request.uri, source.uri);
    expect(request.headers['Authorization'], 'Bearer ya29.access');
  });

  test('should wait for the server longer than for a search', () async {
    final server = _Server();

    await _resolve(server: server);

    expect(
      server.requests.single.receiveTimeout,
      greaterThanOrEqualTo(const Duration(seconds: 30)),
    );
  });

  test('should keep the path of the server address', () async {
    final source = _sourceOf(await _resolve(baseUrl: 'https://host.test/api/'));

    expect(
      source.uri.toString(),
      'https://host.test/api/v1/streams/khnokW3Mw24',
    );
  });

  test('should ask for AAC where Opus cannot be played', () async {
    final source = _sourceOf(await _resolve(mp4Only: true));

    expect(
      source.uri.toString(),
      'https://api.test/v1/streams/khnokW3Mw24?container=mp4',
    );
  });

  test('should ask for the quality chosen for the network', () async {
    final source = _sourceOf(await _resolve(quality: AudioQuality.low));

    expect(
      source.uri.toString(),
      'https://api.test/v1/streams/khnokW3Mw24?quality=low',
    );
  });

  test('should ask for AAC at the chosen quality', () async {
    final source = _sourceOf(
      await _resolve(mp4Only: true, quality: AudioQuality.normal),
    );

    expect(
      source.uri.toString(),
      'https://api.test/v1/streams/khnokW3Mw24?container=mp4&quality=normal',
    );
  });

  test('should never put the token in the address', () async {
    final server = _Server();

    final source = _sourceOf(await _resolve(server: server));

    expect(source.uri.toString(), isNot(contains('ya29')));
    expect(server.requests.single.uri.toString(), isNot(contains('ya29')));
  });

  test('should not play without a valid session', () async {
    final server = _Server();

    final outcome = await _resolve(
      server: server,
      token: const Err(_SessionFailure()),
    );

    expect(_failureOf(outcome), PlaybackFailure.unexpected);
    expect(server.requests, isEmpty);
  });

  test('should report a track that YouTube does not serve', () async {
    final outcome = await _resolve(server: _Server(404));

    expect(_failureOf(outcome), PlaybackFailure.unavailable);
  });

  for (final status in [401, 502, 503]) {
    test('should report a server answering $status as unexpected', () async {
      final outcome = await _resolve(server: _Server(status));

      expect(_failureOf(outcome), PlaybackFailure.unexpected);
    });
  }

  test('should tell when YouTube blocks the server', () async {
    final outcome = await _resolve(
      server: _Server(503, {
        'retry-after': ['900'],
      }),
    );

    expect(_failureOf(outcome), PlaybackFailure.blocked);
  });

  for (final type in [
    DioExceptionType.connectionError,
    DioExceptionType.connectionTimeout,
    DioExceptionType.receiveTimeout,
  ]) {
    test('should report a missing network ($type)', () async {
      final outcome = await _resolve(server: _Server.failing(type));

      expect(_failureOf(outcome), PlaybackFailure.offline);
    });
  }

  group('Tracks kept ready', () {
    RelayStreamResolver resolverOn(_Server server) => RelayStreamResolver(
      _Tokens(const Success('ya29.access')),
      Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = server,
      mp4Only: false,
    );

    test('should prepare the next tracks ahead of time', () async {
      final server = _Server();

      resolverOn(server).keepReady([_track, _other('4whD6uAryMs')]);
      await pumpEventQueue();

      expect(server.requests.map((r) => (r.method, r.uri.path)), [
        ('HEAD', '/v1/streams/khnokW3Mw24'),
        ('HEAD', '/v1/streams/4whD6uAryMs'),
      ]);
    });

    test('should play a prepared track without asking again', () async {
      final server = _Server();
      final resolver = resolverOn(server)..keepReady([_track]);

      final source = _sourceOf(await resolver.resolve(_track));

      expect(server.requests, hasLength(1));
      expect(source.headers, {'Authorization': 'Bearer ya29.access'});
    });
  });
}
