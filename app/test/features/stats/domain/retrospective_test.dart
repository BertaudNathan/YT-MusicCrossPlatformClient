import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/stats/domain/retrospective.dart';

void main() {
  group('isRetrospectiveReady', () {
    for (final (name, year, today, ready) in [
      ('the last day of November', 2026, DateTime.utc(2026, 11, 30, 23), false),
      ('the first of December', 2026, DateTime.utc(2026, 12), true),
      ('the last day of the year', 2026, DateTime.utc(2026, 12, 31, 23), true),
      ('a past year, in January', 2025, DateTime.utc(2026), true),
      ('a year to come', 2027, DateTime.utc(2026, 12, 31), false),
    ]) {
      test('should be $ready for $name', () {
        expect(isRetrospectiveReady(year, today: today), ready);
      });
    }
  });
}
