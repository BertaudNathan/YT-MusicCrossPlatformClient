import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/application/queue_actions.dart';
import 'package:ytmusic_client/features/player/application/resume_recorder.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';

import '../player_fakes.dart';

final class _RecordingStore implements ResumeStore {
  final saved = <ResumePoint>[];

  @override
  Future<ResumePoint?> load() async => saved.lastOrNull;

  @override
  Future<void> save(ResumePoint point) async => saved.add(point);
}

final class _Recorder {
  new() {
    recorder = ResumeRecorder(session, store);
    addTearDown(session.close);
    addTearDown(recorder.dispose);
  }

  final engine = FakeEngine();
  final store = _RecordingStore();
  late final session = PlaybackSession(FakeResolver(), engine);
  late final ResumeRecorder recorder;

  Future<void> start() async {
    await session.start(
      PlaybackQueue.startingAt([trackOf('one'), trackOf('two')], 0)!,
    );
    await pumpEventQueue();
  }

  void at(int seconds) =>
      engine.positionChanges.add(Duration(seconds: seconds));

  ResumePoint get last => store.saved.last;
}

void main() {
  group('ResumeRecorder', () {
    test('should save the queue when a track starts', () async {
      final r = _Recorder();

      await r.start();

      expect(r.store.saved, hasLength(1));
      expect(r.last.queue.current.title, 'one');
      expect(r.last.position, Duration.zero);
    });

    test('should save the position when playback pauses', () async {
      final r = _Recorder();
      await r.start();
      r.at(3);

      await r.session.toggle();

      expect(r.last.position, const Duration(seconds: 3));
    });

    test('should save the position every ten seconds of listening', () async {
      final r = _Recorder();
      await r.start();

      for (var second = 1; second <= 25; second++) {
        r.at(second);
      }

      expect(r.store.saved.map((p) => p.position.inSeconds), [0, 10, 20]);
    });

    test('should save when moving back in the track', () async {
      final r = _Recorder();
      await r.start();
      r.at(40);

      await r.session.seek(const Duration(seconds: 2));

      expect(r.last.position, const Duration(seconds: 2));
    });

    test('should save the queue when it changes', () async {
      final r = _Recorder();
      await r.start();

      await r.session.addToQueue(trackOf('three'));

      expect(r.last.queue.tracks.map((t) => t.title), ['one', 'two', 'three']);
    });

    test('should save the next track', () async {
      final r = _Recorder();
      await r.start();

      await r.session.next();
      await pumpEventQueue();

      expect(r.last.queue.current.title, 'two');
    });

    test('should save nothing without a queue', () async {
      final r = _Recorder()..at(12);

      expect(r.store.saved, isEmpty);
    });

    test('should stop saving once disposed', () async {
      final r = _Recorder();
      await r.start();
      await r.recorder.dispose();

      await r.session.next();
      await pumpEventQueue();

      expect(r.last.queue.current.title, 'one');
    });
  });
}
