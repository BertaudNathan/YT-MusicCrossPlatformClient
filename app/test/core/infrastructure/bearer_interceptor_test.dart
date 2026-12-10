import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/bearer_interceptor.dart';

final class _Offline extends Failure {
  const new() : super('offline');
}

final class _FakeTokens implements AccessTokenSource {
  Result<String, Failure> current = const Success('token-1');
  Result<String, Failure> renewed = const Success('token-2');
  final rejected = <String>[];

  @override
  Future<Result<String, Failure>> accessToken() async => current;

  @override
  Future<Result<String, Failure>> renewAfterRejection(String token) async {
    rejected.add(token);
    current = renewed;
    return renewed;
  }
}

/// Faux serveur : répond avec les statuts de [statuses], dans l'ordre.
final class _Server implements HttpClientAdapter {
  new(this.statuses);

  final List<int> statuses;
  final authorizations = <String?>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    authorizations.add(options.headers['Authorization'] as String?);
    return ResponseBody.fromString(
      jsonEncode({'ok': true}),
      statuses.removeAt(0),
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(Dio, _Server) _client(_FakeTokens tokens, List<int> statuses) {
  final server = _Server(statuses);
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = server;
  dio.interceptors.add(BearerInterceptor(tokens, retry: dio.fetch));
  return (dio, server);
}

Future<Object?> _errorOf(Future<Object?> request) async {
  try {
    await request;
    return null;
  } on DioException catch (error) {
    return error.error ?? error.response?.statusCode;
  }
}

void main() {
  test('should send the access token as a bearer token', () async {
    final (dio, server) = _client(_FakeTokens(), [200]);

    await dio.get<Object?>('/v1/me');

    expect(server.authorizations, ['Bearer token-1']);
  });

  test('should not send a request without a valid token', () async {
    final tokens = _FakeTokens()..current = const Err(_Offline());
    final (dio, server) = _client(tokens, [200]);

    expect(await _errorOf(dio.get<Object?>('/v1/me')), isA<_Offline>());
    expect(server.authorizations, isEmpty);
  });

  test('should renew a refused token and replay the request once', () async {
    final tokens = _FakeTokens();
    final (dio, server) = _client(tokens, [401, 200]);

    final response = await dio.get<Object?>('/v1/me');

    expect(response.statusCode, 200);
    expect(tokens.rejected, ['token-1']);
    expect(server.authorizations, ['Bearer token-1', 'Bearer token-2']);
  });

  test('should give up when the renewed token is refused too', () async {
    final tokens = _FakeTokens();
    final (dio, server) = _client(tokens, [401, 401]);

    expect(await _errorOf(dio.get<Object?>('/v1/me')), 401);
    expect(tokens.rejected, hasLength(1));
    expect(server.authorizations, hasLength(2));
  });

  test('should report why the token could not be renewed', () async {
    final tokens = _FakeTokens()..renewed = const Err(_Offline());
    final (dio, _) = _client(tokens, [401]);

    expect(await _errorOf(dio.get<Object?>('/v1/me')), isA<_Offline>());
  });

  test('should let other errors through without renewing', () async {
    final tokens = _FakeTokens();
    final (dio, _) = _client(tokens, [500]);

    expect(await _errorOf(dio.get<Object?>('/v1/me')), 500);
    expect(tokens.rejected, isEmpty);
  });
}
