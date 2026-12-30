import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_listening_store.dart';
import 'package:ytmusic_client/features/stats/infrastructure/memory_listening_store.dart';

import '../stats_fakes.dart';

SpaceDatabase _database() {
  final db = SpaceDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

void main() {
  _behaviour('DriftListeningStore', () => DriftListeningStore(_database()));
  _behaviour('MemoryListeningStore', MemoryListeningStore.new);
  _driftTests();
}

void _behaviour(String name, ListeningStore Function() open) {
  group(name, () {
    test('should give back a listen as it was', () async {
      final store = open();
      final event = listeningOf(
        1,
        startedAt: DateTime.utc(2026, 7, 14, 22, 5, 3, 120),
        utcOffset: const Duration(hours: 5, minutes: 30),
        listened: const Duration(seconds: 187, milliseconds: 250),
      );

      await store.save(event);

      final [kept] = await store.ofYear(2026);
      expect(kept.id, event.id);
      expect(kept.track.id, event.track.id);
      expect(kept.track.title, 'Get Lucky');
      expect(kept.track.artists, event.track.artists);
      expect(kept.startedAt, event.startedAt);
      expect(kept.startedAt.isUtc, isTrue);
      expect(kept.utcOffset, event.utcOffset);
      expect(kept.listened, event.listened);
      expect(kept.qualified, isTrue);
    });

    test('should replace a listen saved again', () async {
      final store = open();
      final startedAt = DateTime.utc(2026, 7, 14);
      await store.save(
        listeningOf(
          1,
          startedAt: startedAt,
          listened: const Duration(seconds: 10),
        ),
      );

      await store.save(listeningOf(1, startedAt: startedAt));

      final [kept] = await store.ofYear(2026);
      expect(kept.listened, const Duration(minutes: 3));
    });

    test('should sort listens by local year, oldest first', () async {
      final store = open();
      final newYear = DateTime.utc(2026, 12, 31, 23, 30);
      await store.save(
        listeningOf(1, startedAt: newYear, utcOffset: const Duration(hours: 1)),
      );
      await store.save(listeningOf(2, startedAt: newYear));
      await store.save(listeningOf(3, startedAt: DateTime.utc(2026)));

      final years = [
        for (final year in [2025, 2026, 2027])
          [for (final event in await store.ofYear(year)) event.id],
      ];

      expect(years, [
        isEmpty,
        [eventIdOf(3), eventIdOf(2)],
        [eventIdOf(1)],
      ]);
    });

    test('should tell every change of a year', () async {
      final store = open();
      final counts = <int>[];
      final watching = store
          .watchYear(2026)
          .listen((events) => counts.add(events.length));
      addTearDown(watching.cancel);
      await pumpEventQueue();

      await store.save(listeningOf(1, startedAt: DateTime.utc(2026, 6)));
      await pumpEventQueue();
      await store.erase(const EveryListen());
      await pumpEventQueue();

      expect(counts, [0, 1, 0]);
    });

    test('should tell the local years with a listen, latest first', () async {
      final store = open();
      final years = <List<int>>[];
      final watching = store.watchYears().listen(years.add);
      addTearDown(watching.cancel);
      await pumpEventQueue();

      await store.save(listeningOf(1, startedAt: DateTime.utc(2025, 6)));
      await store.save(listeningOf(2, startedAt: DateTime.utc(2025, 7)));
      await store.save(
        listeningOf(
          3,
          startedAt: DateTime.utc(2025, 12, 31, 23, 30),
          utcOffset: const Duration(hours: 1),
        ),
      );
      await pumpEventQueue();

      expect(years.first, isEmpty);
      expect(years.last, [2026, 2025]);
      expect(await store.years(), [2026, 2025]);
    });

    test('should remove every listen', () async {
      final store = open();
      for (final year in [2025, 2026]) {
        await store.save(listeningOf(year, startedAt: DateTime.utc(year, 6)));
      }

      await store.erase(const EveryListen());

      expect(await store.ofYear(2025), isEmpty);
      expect(await store.ofYear(2026), isEmpty);
    });

    test('should remove one listen', () async {
      final store = open();
      for (final number in [1, 2]) {
        await store.save(listeningOf(number, startedAt: DateTime.utc(2026)));
      }

      await store.erase(OneListen(eventIdOf(1)));

      final [kept] = await store.ofYear(2026);
      expect(kept.id, eventIdOf(2));
    });

    test('should remove one local year', () async {
      final store = open();
      final newYear = DateTime.utc(2025, 12, 31, 23, 30);
      await store.save(listeningOf(1, startedAt: newYear));
      await store.save(
        listeningOf(2, startedAt: newYear, utcOffset: const Duration(hours: 1)),
      );
      await store.save(listeningOf(3, startedAt: DateTime.utc(2027)));

      await store.erase(const ListensOfYear(2026));

      expect(await store.years(), [2027, 2025]);
    });

    test('should remove the years that are over', () async {
      final store = open();
      for (final (number, year) in [2023, 2024, 2025, 2026].indexed) {
        await store.save(listeningOf(number, startedAt: DateTime.utc(year, 6)));
      }

      await store.erase(const ListensBefore(2025));

      final kept = [
        for (final year in [2023, 2024, 2025, 2026])
          (await store.ofYear(year)).length,
      ];
      expect(kept, [0, 0, 1, 1]);
    });
  });
}

void _driftTests() => group('DriftListeningStore, base', () {
  test('should keep only the name and page of an artist', () async {
    final db = _database();
    final event = listeningOf(1, startedAt: DateTime.utc(2026));

    await DriftListeningStore(db).save(
      ListeningEvent(
        id: event.id,
        track: ListenedTrack(
          id: event.track.id,
          title: event.track.title,
          artists: [
            Credit(
              'Daft Punk',
              artwork: ArtworkUrl.parse('https://lh3.googleusercontent.com/a'),
            ),
          ],
        ),
        startedAt: event.startedAt,
        utcOffset: event.utcOffset,
        listened: event.listened,
        qualified: event.qualified,
      ),
    );

    final row = await db.select(db.listeningEventEntries).getSingle();
    expect(row.artists, '[{"name":"Daft Punk","pageId":null}]');
  });

  test('should ignore a row it cannot read', () async {
    final db = _database();
    final store = DriftListeningStore(db);
    await store.save(listeningOf(1, startedAt: DateTime.utc(2026)));
    await db
        .update(db.listeningEventEntries)
        .write(
          const ListeningEventEntriesCompanion(videoId: Value('../secret')),
        );

    expect(await store.ofYear(2026), isEmpty);
  });
});
