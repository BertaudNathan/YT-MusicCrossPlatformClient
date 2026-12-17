import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/server_probe.dart';

import '../../features/search/infrastructure/fake_server.dart';

void main() {
  group('HttpServerProbe', () {
    test('should find the server reachable when its health answers', () async {
      final server = FakeServer(200, '{"status":"ok"}');

      expect(await HttpServerProbe(dioOn(server)).isReachable(), isTrue);
      expect(server.requests.single.path, '/v1/health');
    });

    test('should find the server out of reach without an answer', () async {
      final server = FakeServer.failing(DioExceptionType.connectionTimeout);

      expect(await HttpServerProbe(dioOn(server)).isReachable(), isFalse);
    });

    test('should find the server out of reach when it fails', () async {
      expect(
        await HttpServerProbe(dioOn(FakeServer(503))).isReachable(),
        isFalse,
      );
    });
  });

  group('hasNetwork', () {
    test('should have a network on any interface but none', () {
      expect(hasNetwork([ConnectivityResult.wifi]), isTrue);
      expect(hasNetwork([ConnectivityResult.vpn]), isTrue);
      expect(hasNetwork([ConnectivityResult.none]), isFalse);
      expect(hasNetwork(const []), isFalse);
    });
  });
}
