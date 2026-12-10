import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/infrastructure/http_session_probe.dart';

/// Faux serveur : répond [status], ou coupe la connexion.
final class _Server implements HttpClientAdapter {
  new(this.status, {this.offline = false});

  final int status;
  final bool offline;
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    if (offline) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    return ResponseBody.fromString('{}', status);
  }

  @override
  void close({bool force = false}) {}
}

HttpSessionProbe _probe(_Server server) => HttpSessionProbe(
  Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = server,
);

void main() {
  test('should ask the server who the token belongs to', () async {
    final server = _Server(200);

    await _probe(server).confirm();

    expect(server.paths, ['/v1/me']);
  });

  for (final (label, server) in [
    ('a refusal', _Server(401)),
    ('a lost connection', _Server(0, offline: true)),
  ]) {
    test('should never fail on $label', () async {
      await expectLater(_probe(server).confirm(), completes);
    });
  }
}
