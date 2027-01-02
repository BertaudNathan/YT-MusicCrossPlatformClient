import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';

import '../player_fakes.dart';

/// File de titres « t0 », « t1 »… sans réseau : seuls ceux donnés comme
/// gardés sur l'appareil se lisent.
final class _Offline {
  new({this.count = 50, Set<int> kept = const {}}) {
    for (var i = 0; i < count; i++) {
      final id = trackOf('t$i').id.value;
      if (kept.contains(i)) {
        resolver.onDevice.add(id);
      } else {
        resolver.unreachable.add(id);
        resolver.failing[id] = PlaybackFailure.offline;
      }
    }
    session.events.listen(events.add);
    addTearDown(session.close);
  }

  final int count;
  final engine = FakeEngine();
  final resolver = FakeResolver();
  late final session = PlaybackSession(resolver, engine);
  final events = <PlaybackEvent>[];

  Iterable<TrackFailed> get failures => events.whereType<TrackFailed>();
  String? get title => session.state.track?.title;

  Future<void> start(int index, {bool repeating = false}) async {
    final queue = PlaybackQueue.startingAt([
      for (var i = 0; i < count; i++) trackOf('t$i'),
    ], index)!;
    await session.start(
      repeating ? queue.withRepeat(PlaybackRepeat.all) : queue,
    );
    await pumpEventQueue();
  }

  Future<void> finishTrack() async {
    engine.completions.add(null);
    await pumpEventQueue();
  }
}

void main() {
  test('should say once that nothing can play, and stop', () async {
    final s = _Offline();

    await s.start(0);

    expect(s.failures.single.failure, PlaybackFailure.offline);
    expect(s.resolver.asked, hasLength(1));
    expect(s.session.state.status, PlaybackStatus.paused);
  });

  test('should jump to the next downloaded track', () async {
    final s = _Offline(kept: {7});

    await s.start(0);

    expect(s.title, 't7');
    expect(s.failures, hasLength(1));
    expect(s.session.state.status, PlaybackStatus.playing);
  });

  test('should play the downloaded tracks one after the other', () async {
    final s = _Offline(kept: {1, 4, 9});
    await s.start(1);

    await s.finishTrack();
    expect(s.title, 't4');
    await s.session.next();
    expect(s.title, 't9');
    await s.session.previous();
    expect(s.title, 't4');

    expect(s.failures, isEmpty);
  });

  test('should repeat only the downloaded tracks', () async {
    final s = _Offline(kept: {1, 4});
    await s.start(4, repeating: true);

    await s.finishTrack();

    expect(s.title, 't1');
    expect(s.failures, isEmpty);
  });

  test('should tell again when another track is chosen', () async {
    final s = _Offline();
    await s.start(0);

    await s.session.jumpTo(3);
    await pumpEventQueue();

    expect(s.failures, hasLength(2));
  });

  test('should name the lost network when a stream breaks', () async {
    final s = _Offline(count: 3);
    s.resolver.failing.clear();
    await s.start(0);

    s.engine.failureEvents.add(PlaybackFailure.unexpected);
    await pumpEventQueue();

    expect(s.failures.single.failure, PlaybackFailure.offline);
  });

  test('should not count twice a failure told while loading', () async {
    final s = _Offline(count: 3, kept: {0, 1, 2});
    final loading = s.start(0);
    s.engine
      ..loadOutcome = const Err(PlaybackFailure.unexpected)
      ..failureEvents.add(PlaybackFailure.unexpected);
    await loading;

    expect(s.engine.loaded, hasLength(3));
    expect(s.failures, hasLength(1));
  });

  group('YouTube blocks the server', () {
    _Offline blocked({Set<int> kept = const {}}) {
      final s = _Offline(kept: kept);
      s.resolver.unreachable.clear();
      s.resolver.failing.updateAll((_, _) => PlaybackFailure.blocked);
      return s;
    }

    test('should stop without trying the other tracks', () async {
      final s = blocked();

      await s.start(0);

      expect(s.failures.single.failure, PlaybackFailure.blocked);
      expect(s.resolver.asked, hasLength(1));
      expect(s.session.state.status, PlaybackStatus.paused);
    });

    test('should say why it stops after an unavailable track', () async {
      final s = blocked();
      s.resolver.failing[trackOf('t0').id.value] = PlaybackFailure.unavailable;

      await s.start(0);

      expect(
        [for (final event in s.failures) event.failure],
        [PlaybackFailure.unavailable, PlaybackFailure.blocked],
      );
      expect(s.resolver.asked, hasLength(2));
    });

    test('should go on with the next downloaded track', () async {
      final s = blocked(kept: {7});

      await s.start(0);

      expect(s.title, 't7');
      expect(s.resolver.asked, hasLength(2));
    });
  });
}
