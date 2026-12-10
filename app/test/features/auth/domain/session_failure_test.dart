import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/domain/session_failure.dart';

void main() {
  test('should expose stable codes', () {
    expect(
      [
        SessionFailure.expired,
        SessionFailure.network,
        SessionFailure.unavailable,
        SessionFailure.unexpected,
      ].map((failure) => failure.code),
      [
        'session_expired',
        'session_network',
        'session_unavailable',
        'session_unexpected',
      ],
    );
  });
}
