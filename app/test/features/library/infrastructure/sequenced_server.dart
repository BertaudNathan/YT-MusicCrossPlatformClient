import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Faux serveur qui donne chaque réponse à son tour, et garde les corps.
final class SequencedServer implements HttpClientAdapter {
  new(this._answers);

  final List<(int, String)> _answers;
  final requests = <RequestOptions>[];
  final bodies = <Uint8List>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final chunks = await requestStream?.toList() ?? const [];
    bodies.add(Uint8List.fromList([for (final c in chunks) ...c]));
    final (status, body) = _answers.removeAt(0);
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

  Dio dio() =>
      Dio(BaseOptions(baseUrl: 'https://api.test'))..httpClientAdapter = this;
}
