import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_ids.dart';

import '../stats_fakes.dart';

void main() {
  group('isQualifiedPlay', () {
    const minutes = Duration(minutes: 4);
    const short = Duration(seconds: 20);

    for (final (listened, duration, expected) in [
      (const Duration(seconds: 30), minutes, true),
      (const Duration(milliseconds: 29999), minutes, false),
      (const Duration(seconds: 30), null, true),
      (const Duration(seconds: 20), null, false),
      (short, short, true),
      // Les positions arrivent par à-coups : la fin peut manquer d'un rien.
      (const Duration(milliseconds: 19200), short, true),
      (const Duration(seconds: 18), short, false),
      (Duration.zero, Duration.zero, false),
    ]) {
      test('should be $expected after $listened of $duration', () {
        expect(isQualifiedPlay(listened, duration: duration), expected);
      });
    }
  });

  group('ListeningEvent', () {
    test('should belong to the year of the place where it started', () {
      final startedAt = DateTime.utc(2026, 12, 31, 23, 30);

      final paris = listeningOf(
        1,
        startedAt: startedAt,
        utcOffset: const Duration(hours: 1),
      );
      final montreal = listeningOf(
        2,
        startedAt: startedAt,
        utcOffset: const Duration(hours: -5),
      );

      expect((paris.year, montreal.year), (2027, 2026));
    });
  });

  group('identifiers', () {
    test('should refuse what is not a random UUID', () {
      for (final raw in [
        '',
        'abc',
        '00000000-0000-1000-8000-000000000001',
        '00000000-0000-4000-8000-000000000001\n',
      ]) {
        expect(
          ListeningEventId.create(raw).fold((_) => null, (f) => f.code),
          'listening_invalid_event',
          reason: raw,
        );
      }
      expect(eventIdOf(1), eventIdOf(1));
      expect(eventIdOf(1), isNot(eventIdOf(2)));
    });

    test('should refuse a malformed track', () {
      expect(
        ListenedTrackId.create('../secret').fold((_) => null, (f) => f.code),
        'listening_invalid_track',
      );
    });
  });
}
