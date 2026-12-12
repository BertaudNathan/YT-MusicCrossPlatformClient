import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/infrastructure/network_kind.dart';

void main() {
  group('networkKindOf', () {
    test('should be mobile on mobile data alone', () {
      expect(networkKindOf([ConnectivityResult.mobile]), NetworkKind.mobile);
    });

    test('should be unmetered on Wi-Fi or Ethernet', () {
      expect(networkKindOf([ConnectivityResult.wifi]), NetworkKind.unmetered);
      expect(
        networkKindOf([ConnectivityResult.ethernet]),
        NetworkKind.unmetered,
      );
    });

    test('should prefer Wi-Fi when mobile data is also on', () {
      expect(
        networkKindOf([ConnectivityResult.mobile, ConnectivityResult.wifi]),
        NetworkKind.unmetered,
      );
    });

    test('should be unmetered when the network is unknown', () {
      expect(networkKindOf([ConnectivityResult.none]), NetworkKind.unmetered);
      expect(networkKindOf(const []), NetworkKind.unmetered);
      expect(networkKindOf([ConnectivityResult.vpn]), NetworkKind.unmetered);
    });

    test('should be mobile behind a VPN on mobile data', () {
      expect(
        networkKindOf([ConnectivityResult.vpn, ConnectivityResult.mobile]),
        NetworkKind.mobile,
      );
    });
  });
}
