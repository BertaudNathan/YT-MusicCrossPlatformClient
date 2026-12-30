import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_retention.dart';
import 'package:ytmusic_client/features/stats/domain/listening_store.dart';
import 'package:ytmusic_client/features/stats/infrastructure/memory_listening_store.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_retention_controller.dart';

import '../../auth/application/space_fakes.dart';
import '../../player/player_fakes.dart';
import '../../player/presentation/player_harness.dart';
import '../stats_fakes.dart';

/// Un compte qui a une écoute par an, de 2020 à 2026, ouvert en juin 2026.
final class _Account {
  new(this.retention, {ListeningStore? broken}) {
    container = ProviderContainer(
      overrides: [
        ...doubles.overrides,
        accountSpacesProvider.overrideWithValue(FakeAccountSpaces()),
        listeningStoreProvider.overrideWithValue(broken ?? store),
        listeningConsentStoreProvider.overrideWithValue(
          FakeListeningConsentStore(true),
        ),
        listeningRetentionStoreProvider.overrideWithValue(retention),
        clockProvider.overrideWithValue(FixedClock(DateTime.utc(2026, 6, 15))),
        listeningTimeProvider.overrideWithValue(() => elapsed),
      ],
    );
    addTearDown(container.dispose);
  }

  final FakeListeningRetentionStore retention;
  final store = MemoryListeningStore();
  final doubles = PlayerDoubles();
  Duration elapsed = Duration.zero;
  late final ProviderContainer container;

  Future<void> open() async {
    for (var year = 2020; year <= 2026; year++) {
      await store.save(listeningOf(year, startedAt: DateTime.utc(year, 6)));
    }
    container.listen(listeningRecorderProvider, (_, _) {});
    await pumpEventQueue();
  }

  Future<RetentionOutcome> keep(ListeningRetention retention) =>
      container.read(keepListeningProvider)(retention);
}

void main() {
  for (final (retention, first) in [
    (ListeningRetention.oneYear, 2026),
    (ListeningRetention.twoYears, 2025),
    (ListeningRetention.fiveYears, 2022),
  ]) {
    test('should purge what is before $first when opening', () async {
      final a = _Account(FakeListeningRetentionStore(retention));

      await a.open();

      expect((await a.store.years()).last, first);
    });
  }

  test('should purge nothing while the choice is unreadable', () async {
    final a = _Account(FakeListeningRetentionStore()..broken = true);

    await a.open();

    expect((await a.store.years()).last, 2020);
  });

  test('should purge at once when less is kept', () async {
    final a = _Account(FakeListeningRetentionStore());
    await a.open();

    expect(await a.keep(ListeningRetention.oneYear), RetentionOutcome.applied);

    expect(a.retention.kept, ListeningRetention.oneYear);
    expect(
      a.container.read(listeningRetentionProvider),
      ListeningRetention.oneYear,
    );
    expect(await a.store.years(), [2026]);
  });

  test('should delete nothing when the choice is not saved', () async {
    final a = _Account(FakeListeningRetentionStore());
    await a.open();
    a.retention.broken = true;

    expect(await a.keep(ListeningRetention.oneYear), RetentionOutcome.notSaved);

    expect(
      a.container.read(listeningRetentionProvider),
      ListeningRetention.twoYears,
    );
    expect(await a.store.years(), [2026, 2025]);
  });

  test('should tell when the older listens are still there', () async {
    final a = _Account(
      FakeListeningRetentionStore(),
      broken: ClosedListeningStore(),
    );
    await a.open();

    expect(
      await a.keep(ListeningRetention.oneYear),
      RetentionOutcome.notErased,
    );

    expect(a.retention.kept, ListeningRetention.oneYear);
  });

  test('should not cut the current listen in two', () async {
    final a = _Account(FakeListeningRetentionStore());
    await a.open();
    final session = a.container.read(playbackSessionProvider);
    await session.start(PlaybackQueue.startingAt([trackOf('one')], 0)!);
    await pumpEventQueue();
    a.elapsed = const Duration(seconds: 20);
    a.doubles.engine.positionChanges.add(a.elapsed);
    await pumpEventQueue();

    await a.keep(ListeningRetention.fiveYears);
    await pumpEventQueue();
    a.elapsed = const Duration(seconds: 45);
    a.doubles.engine.positionChanges.add(a.elapsed);
    await session.toggle();

    final [_, listen] = await a.store.ofYear(2026);
    expect(listen.listened, a.elapsed);
  });
}
