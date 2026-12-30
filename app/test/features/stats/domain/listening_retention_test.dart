import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/stats/domain/listening_retention.dart';

import '../stats_fakes.dart';

void main() {
  test('should count the current year in what is kept', () {
    expect(
      [for (final kept in ListeningRetention.values) kept.firstYear(2026)],
      [2026, 2025, 2022],
    );
  });

  test('should keep this year and the one before by default', () {
    expect(ListeningRetention.standard.firstYear(2026), 2025);
  });

  test('should let go of the local years before, and only them', () {
    final expired = ListeningRetention.oneYear.expiredIn(2026);
    final newYear = DateTime.utc(2025, 12, 31, 23, 30);

    expect(expired.covers(listeningOf(1, startedAt: newYear)), isTrue);
    expect(
      expired.covers(
        listeningOf(2, startedAt: newYear, utcOffset: const Duration(hours: 1)),
      ),
      isFalse,
    );
  });
}
