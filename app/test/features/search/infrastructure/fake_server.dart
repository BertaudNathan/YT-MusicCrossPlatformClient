import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:ytmusic_client/core/domain/failure.dart';

/// Session sans jeton valide, comme la signale l'intercepteur.
final class SessionFailure extends Failure {
  const new() : super('session_expired');
}

/// Faux serveur : répond [status] avec [body], coupe la connexion, ou refuse
/// la requête avant envoi comme le fait l'intercepteur sans jeton.
final class FakeServer implements HttpClientAdapter {
  new(this.status, [this.body = '{}']) : error = null;

  new failing(this.error) : status = 0, body = '';

  int status;
  String body;
  Object? error;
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

/// Client HTTP branché sur [server].
Dio dioOn(FakeServer server) =>
    Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = server;
