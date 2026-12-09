import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/session_failure.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_token_refresher.dart';

import '../application/auth_fakes.dart';

/// Faux serveur : renvoie [status] et [body], ou lève [error].
final class _Server implements HttpClientAdapter {
  new(this.status, this.body, {this.error});

  final int status;
  final Object body;
  final DioExceptionType? error;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (error case final type?) {
      throw DioException(requestOptions: options, type: type);
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(HttpTokenRefresher, _Server) _refresher(
  int status,
  Object body, {
  DioExceptionType? error,
}) {
  final server = _Server(status, body, error: error);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = server;
  return (HttpTokenRefresher(dio, FakeClock()), server);
}

SessionFailure? _failure(Result<SessionTokens, SessionFailure> result) =>
    result.fold((_) => null, (failure) => failure);

void main() {
  test('should send the refresh token in the body', () async {
    final (refresher, server) = _refresher(200, {
      'accessToken': 'ya29.fresh',
      'expiresIn': 3600,
      'refreshToken': null,
    });

    final result = await refresher.refresh('1//refresh');

    expect(
      result.fold((tokens) => tokens.accessToken, (_) => null),
      'ya29.fresh',
    );
    expect(
      result.fold((tokens) => tokens.expiresAt, (_) => null),
      testNow.add(const Duration(hours: 1)),
    );
    expect(server.requests.single.method, 'POST');
    expect(server.requests.single.path, '/v1/auth/refresh');
    expect(server.requests.single.data, {'refreshToken': '1//refresh'});
  });

  test('should refuse an answer with invalid tokens', () async {
    final (refresher, _) = _refresher(200, {
      'accessToken': '',
      'expiresIn': 3600,
      'refreshToken': null,
    });

    expect(
      _failure(await refresher.refresh('1//r')),
      SessionFailure.unexpected,
    );
  });

  test('should refuse an answer with missing fields', () async {
    final (refresher, _) = _refresher(200, {'accessToken': 'ya29'});

    expect(
      _failure(await refresher.refresh('1//r')),
      SessionFailure.unexpected,
    );
  });

  for (final (label, status, error, expected) in [
    ('a refusal as expired', 401, null, SessionFailure.expired),
    ('a Google outage', 502, null, SessionFailure.unavailable),
    ('a missing OAuth client', 503, null, SessionFailure.unavailable),
    ('an unexpected status', 418, null, SessionFailure.unexpected),
    ('offline', 0, DioExceptionType.connectionError, SessionFailure.network),
    ('a timeout', 0, DioExceptionType.receiveTimeout, SessionFailure.network),
    (
      'an unknown error',
      0,
      DioExceptionType.unknown,
      SessionFailure.unexpected,
    ),
  ]) {
    test('should map $label', () async {
      final (refresher, _) = _refresher(status, {}, error: error);

      expect(_failure(await refresher.refresh('1//r')), expected);
    });
  }
}
