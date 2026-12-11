import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/auth/domain/space_failure.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';
import 'package:ytmusic_client/features/player/infrastructure/drift_resume_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/memory_resume_store.dart';
import 'package:ytmusic_client/features/player/presentation/playback_resume.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';

import '../player_fakes.dart';
import 'player_harness.dart';

ResumePoint _point() => ResumePoint(
  queue: PlaybackQueue.startingAt([trackOf('one'), trackOf('two')], 1)!,
  position: const Duration(seconds: 42),
);

ProviderContainer _container(ResumeStore store) {
  final container = ProviderContainer(
    overrides: [
      ...PlayerDoubles().overrides,
      resumeStoreProvider.overrideWithValue(store),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  _storeTests();

  group('playbackResumeProvider', () {
    test('should put back the saved queue, paused', () async {
      final store = MemoryResumeStore();
      await store.save(_point());
      final container = _container(store)..read(playbackResumeProvider);

      await pumpEventQueue();

      final state = container.read(playbackSessionProvider).state;
      expect(state.track?.title, 'two');
      expect(state.status, PlaybackStatus.paused);
      expect(state.position, const Duration(seconds: 42));
    });

    test('should leave the player empty with nothing saved', () async {
      final container = _container(MemoryResumeStore())
        ..read(playbackResumeProvider);

      await pumpEventQueue();

      expect(container.read(playbackSessionProvider).state.queue, isNull);
    });

    test('should save what is played', () async {
      final store = MemoryResumeStore();
      final container = _container(store)..read(playbackResumeProvider);

      await container
          .read(playbackSessionProvider)
          .start(PlaybackQueue.startingAt([trackOf('three')], 0)!);
      await pumpEventQueue();

      expect((await store.load())?.queue.current.title, 'three');
    });
  });
}

void _storeTests() {
  group('resumeStoreProvider', () {
    test('should not use the last space while the next one opens', () async {
      final db = SpaceDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final spaces = [
        Future.syncValue(Success<SpaceDatabase, SpaceFailure>(db)),
        Completer<Result<SpaceDatabase, SpaceFailure>?>().future,
      ];
      final container = ProviderContainer(
        overrides: [
          ...PlayerDoubles().overrides,
          openSpaceProvider.overrideWith((ref) {
            ref.watch(authStateProvider);
            return spaces.removeAt(0);
          }),
        ],
      );
      addTearDown(container.dispose);
      container.listen(resumeStoreProvider, (_, _) {});
      await pumpEventQueue();
      expect(container.read(resumeStoreProvider), isA<DriftResumeStore>());

      container.read(authStateProvider.notifier).signedIn(otherAccount);
      await pumpEventQueue();

      expect(container.read(resumeStoreProvider), isA<MemoryResumeStore>());
    });
  });
}
