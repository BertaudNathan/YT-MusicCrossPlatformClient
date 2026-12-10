import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/clock.dart';

void main() {
  test('should give the current time in UTC', () {
    final before = DateTime.now();

    final now = const SystemClock().now();

    expect(now.isUtc, isTrue);
    expect(now.isBefore(before), isFalse);
  });
}
