import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/clock.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_listening_store.dart';
import 'package:ytmusic_client/features/stats/infrastructure/memory_listening_store.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

import '../../auth/application/space_fakes.dart';
import '../../auth/presentation/space_switch_harness.dart';
import '../../player/player_fakes.dart';
import '../../player/presentation/player_harness.dart';
import '../stats_fakes.dart';

final class _Clock implements Clock {
  @override
  DateTime now() => DateTime.utc(2026, 6, 15);
}

void main() {
  test('should record what the player plays', () async {
    final doubles = PlayerDoubles();
    final store = MemoryListeningStore();
    var elapsed = Duration.zero;
    final container = ProviderContainer(
      overrides: [
        ...doubles.overrides,
        accountSpacesProvider.overrideWithValue(FakeAccountSpaces()),
        listeningStoreProvider.overrideWithValue(store),
        listeningConsentStoreProvider.overrideWithValue(
          FakeListeningConsentStore(true),
        ),
        clockProvider.overrideWithValue(_Clock()),
        listeningTimeProvider.overrideWithValue(() => elapsed),
      ],
    );
    addTearDown(container.dispose);
    container.listen(listeningRecorderProvider, (_, _) {});
    await pumpEventQueue();
    final session = container.read(playbackSessionProvider);
    await session.start(PlaybackQueue.startingAt([trackOf('one')], 0)!);
    await pumpEventQueue();

    elapsed = const Duration(seconds: 45);
    doubles.engine.positionChanges.add(elapsed);
    await session.toggle();

    final [event] = await store.ofYear(2026);
    expect(event.listened, elapsed);
  });

  test('should never write in the space of the last account', () async {
    final switching = SpaceSwitch();
    final container = ProviderContainer(overrides: switching.overrides);
    addTearDown(container.dispose);
    container.listen(listeningStoreProvider, (_, _) {});
    await pumpEventQueue();
    expect(container.read(listeningStoreProvider), isA<DriftListeningStore>());

    switching.switchAccount(container);
    await pumpEventQueue();

    expect(container.read(listeningStoreProvider), isA<MemoryListeningStore>());
  });
}
