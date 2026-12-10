import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_token_revoker.dart';

/// Faux serveur : répond [status], ou lève [error].
final class _Server implements HttpClientAdapter {
  new(this.status, {this.error});

  final int status;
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
    return ResponseBody.fromString('', status);
  }

  @override
  void close({bool force = false}) {}
}

HttpTokenRevoker _revoker(_Server server) => HttpTokenRevoker(
  Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = server,
);

void main() {
  group('HttpTokenRevoker', () {
    test('should send the token in the body of POST /v1/auth/revoke', () async {
      final server = _Server(204);

      await _revoker(server).revoke('1//refresh');

      final request = server.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/v1/auth/revoke');
      expect(request.data, {'token': '1//refresh'});
      expect(jsonEncode(request.queryParameters), isNot(contains('1//')));
    });

    for (final (name, server) in [
      ('offline', _Server(0, error: DioExceptionType.connectionError)),
      ('Google is down', _Server(502)),
      ('the server is not configured', _Server(503)),
    ]) {
      test('should give up silently when $name', () async {
        await expectLater(_revoker(server).revoke('1//refresh'), completes);
      });
    }
  });
}
