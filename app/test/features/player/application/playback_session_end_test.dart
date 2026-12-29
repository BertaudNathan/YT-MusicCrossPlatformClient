import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/application/resume_recorder.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';

import '../player_fakes.dart';

final class _Store implements ResumeStore {
  ResumePoint? last;

  @override
  Future<ResumePoint?> load() async => last;

  @override
  Future<void> save(ResumePoint point) async => last = point;
}

/// Session dont le dernier titre a été lu. Comme `just_audio`, le moteur se
/// dit encore « en lecture » quand un titre finit.
final class _Ended {
  new() {
    addTearDown(session.close);
  }

  final engine = FakeEngine();
  late final session = PlaybackSession(FakeResolver(), engine);

  Future<void> play() async {
    await session.start(
      PlaybackQueue.startingAt([trackOf('one'), trackOf('two')], 1)!,
    );
    await pumpEventQueue();
    engine.positionChanges.add(const Duration(minutes: 5));
  }

  Future<void> end() async {
    engine.completions.add(null);
    await pumpEventQueue();
  }
}

void main() {
  group('End of the queue', () {
    test('should stop the engine, back at the start of the track', () async {
      final s = _Ended();
      await s.play();

      await s.end();

      expect(s.engine.isPlaying, isFalse);
      expect(s.session.state.status, PlaybackStatus.paused);
      expect(s.session.state.position, Duration.zero);
      expect(s.session.state.track?.title, 'two');
    });

    test('should play the last track again', () async {
      final s = _Ended();
      await s.play();
      await s.end();

      await s.session.toggle();

      expect(s.engine.isPlaying, isTrue);
      expect(s.session.state.status, PlaybackStatus.playing);
    });

    test('should stay silent when moving in the track', () async {
      final s = _Ended();
      await s.play();
      await s.end();

      await s.session.seek(const Duration(minutes: 1));

      expect(s.engine.isPlaying, isFalse);
      expect(s.session.state.position, const Duration(minutes: 1));
    });

    test('should not disturb a track chosen at that very moment', () async {
      final s = _Ended();
      await s.play();

      s.engine.completions.add(null);
      await s.session.jumpTo(0);
      await pumpEventQueue();

      expect(s.session.state.track?.title, 'one');
      expect(s.session.state.status, PlaybackStatus.playing);
      expect(s.engine.isPlaying, isTrue);
      expect(s.engine.calls, isNot(contains('seek 0')));
    });

    test('should resume from the start after a relaunch', () async {
      final s = _Ended();
      final store = _Store();
      final recorder = ResumeRecorder(s.session, store);
      addTearDown(recorder.dispose);
      await s.play();

      await s.end();

      expect(store.last?.position, Duration.zero);
    });
  });
}
