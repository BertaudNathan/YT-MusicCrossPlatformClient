import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/infrastructure/drift_listening_store.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_retention_controller.dart';

import '../../auth/application/space_fakes.dart';
import '../../auth/presentation/space_switch_harness.dart';
import '../../player/player_fakes.dart';
import '../../player/presentation/player_harness.dart';
import '../stats_fakes.dart';

final class _Listening {
  new(this.consent) {
    addTearDown(db.close);
    container = ProviderContainer(
      overrides: [
        ...doubles.overrides,
        accountSpacesProvider.overrideWithValue(FakeAccountSpaces()),
        listeningStoreProvider.overrideWithValue(store),
        listeningConsentStoreProvider.overrideWithValue(consent),
        listeningRetentionStoreProvider.overrideWithValue(
          FakeListeningRetentionStore(),
        ),
        listeningTimeProvider.overrideWithValue(() => _elapsed),
      ],
    );
    addTearDown(container.dispose);
    container.listen(listeningRecorderProvider, (_, _) {});
  }

  final FakeListeningConsentStore? consent;
  final db = SpaceDatabase(NativeDatabase.memory());
  late final store = DriftListeningStore(db);
  final doubles = PlayerDoubles();
  late final ProviderContainer container;
  Duration _elapsed = Duration.zero;

  ListeningConsent get state => container.read(listeningConsentProvider);

  ListeningConsentController get controller =>
      container.read(listeningConsentProvider.notifier);

  Future<void> play() async {
    await pumpEventQueue();
    await container
        .read(playbackSessionProvider)
        .start(PlaybackQueue.startingAt([trackOf('one')], 0)!);
    await pumpEventQueue();
  }

  void hear(int seconds) {
    _elapsed += Duration(seconds: seconds);
    doubles.engine.positionChanges.add(_elapsed);
  }

  Future<int> kept() async {
    await pumpEventQueue();
    return (await db.select(db.listeningEventEntries).get()).length;
  }
}

void main() {
  _recordingTests();
  _choiceTests();
}

void _recordingTests() => group('Recording', () {
  for (final (choice, expected) in [(true, 1), (false, 0), (null, 0)]) {
    test('should keep $expected listen when the choice is $choice', () async {
      final l = _Listening(FakeListeningConsentStore(choice));
      await l.play();

      l.hear(15);

      expect(await l.kept(), expected);
    });
  }

  test('should record nothing without a space', () async {
    final l = _Listening(null);
    await l.play();

    l.hear(15);

    expect(l.state, ListeningConsent.unavailable);
    expect(await l.kept(), 0);
  });

  test('should record nothing when the choice cannot be read', () async {
    final l = _Listening(FakeListeningConsentStore(true)..broken = true);
    await l.play();

    l.hear(15);

    expect(l.state, ListeningConsent.unavailable);
    expect(await l.kept(), 0);
  });

  test('should still remove the years that are over once refused', () async {
    final l = _Listening(FakeListeningConsentStore(false));
    await l.store.save(listeningOf(1, startedAt: DateTime.utc(2001)));

    await pumpEventQueue();

    expect(await l.kept(), 0);
  });
});

void _choiceTests() => group('Choosing', () {
  test('should ask, then remember the answer', () async {
    final consent = FakeListeningConsentStore();
    final l = _Listening(consent);
    await pumpEventQueue();
    expect(l.state, ListeningConsent.unasked);

    expect(await l.controller.allow(), isTrue);

    expect(l.state, ListeningConsent.allowed);
    expect(consent.allowed, isTrue);
  });

  test('should stop at once and keep what was recorded', () async {
    final consent = FakeListeningConsentStore(true);
    final l = _Listening(consent);
    await l.play();
    l.hear(15);

    final saved = await l.container.read(stopListeningProvider)(erase: false);
    l.hear(30);

    expect(saved, isTrue);
    expect(consent.allowed, isFalse);
    expect(await l.kept(), 1);
    expect(
      (await l.db.select(l.db.listeningEventEntries).getSingle()).listenedMs,
      15000,
    );
  });

  test('should erase everything, the current listen included', () async {
    final l = _Listening(FakeListeningConsentStore(true));
    await l.play();
    l
      ..hear(12)
      ..hear(5);

    final erased = await l.container.read(stopListeningProvider)(erase: true);
    l.hear(30);

    expect(erased, isTrue);
    expect(await l.kept(), 0);
  });

  test('should tell when the choice cannot be saved', () async {
    final consent = FakeListeningConsentStore(true);
    final l = _Listening(consent);
    await pumpEventQueue();
    consent.broken = true;

    final saved = await l.container.read(stopListeningProvider)(erase: false);

    expect(saved, isFalse);
    expect(l.state, ListeningConsent.refused);
  });

  test('should tell when the history cannot be erased', () async {
    final l = _Listening(FakeListeningConsentStore(true));
    await pumpEventQueue();
    await l.db.close();

    expect(await l.container.read(stopListeningProvider)(erase: true), isFalse);
  });

  test('should never take the answer of the last account', () async {
    final switching = SpaceSwitch();
    final container = ProviderContainer(overrides: switching.overrides);
    addTearDown(container.dispose);
    container.listen(listeningConsentProvider, (_, _) {});
    await pumpEventQueue();
    await container.read(listeningConsentProvider.notifier).allow();

    switching.switchAccount(container);
    await pumpEventQueue();

    expect(
      container.read(listeningConsentProvider),
      ListeningConsent.unavailable,
    );
  });
});
