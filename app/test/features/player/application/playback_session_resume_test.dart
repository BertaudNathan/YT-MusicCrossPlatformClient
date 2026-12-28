import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';

import '../player_fakes.dart';

final class _Session {
  new() {
    addTearDown(session.close);
  }

  final engine = FakeEngine();
  final resolver = FakeResolver();
  late final session = PlaybackSession(resolver, engine);

  void restore({int index = 1, int seconds = 83}) => session.restore(
    ResumePoint(
      queue: PlaybackQueue.startingAt([
        trackOf('one'),
        trackOf('two'),
        trackOf('three'),
      ], index)!,
      position: Duration(seconds: seconds),
    ),
  );

  Future<void> toggle() async {
    await session.toggle();
    await pumpEventQueue();
  }
}

void main() {
  group('Restoring where playback stopped', () {
    test('should show the saved track paused at its position', () {
      final s = _Session()..restore();

      final state = s.session.state;
      expect(state.track?.title, 'two');
      expect(state.status, PlaybackStatus.paused);
      expect(state.position, const Duration(seconds: 83));
      expect(state.duration, isNull);
    });

    test('should not load anything before the user plays', () {
      final s = _Session()..restore();

      expect(s.resolver.asked, isEmpty);
      expect(s.engine.loaded, isEmpty);
    });

    test('should play from the saved position', () async {
      final s = _Session()..restore();

      await s.toggle();

      expect(s.resolver.asked, ['two________']);
      expect(s.engine.calls, ['seek 83', 'play']);
      expect(s.session.state.status, PlaybackStatus.playing);
      expect(s.session.state.position, const Duration(seconds: 83));
    });

    test(
      'should start a track saved at its beginning without seeking',
      () async {
        final s = _Session()..restore(seconds: 0);

        await s.toggle();

        expect(s.engine.calls, ['play']);
      },
    );

    test(
      'should move the saved position when seeking before playing',
      () async {
        final s = _Session()..restore();

        await s.session.seek(const Duration(seconds: 10));
        await s.session.seekBy(const Duration(seconds: 5));
        expect(s.session.state.position, const Duration(seconds: 15));
        expect(s.engine.calls, isEmpty);

        await s.toggle();
        expect(s.engine.calls, ['seek 15', 'play']);
      },
    );

    test('should play the next track from its beginning', () async {
      final s = _Session()..restore();

      await s.session.next();
      await pumpEventQueue();

      expect(s.session.state.track?.title, 'three');
      expect(s.engine.calls, ['play']);
    });

    test('should start the saved track over on previous', () async {
      final s = _Session()..restore();

      await s.session.previous();
      await s.toggle();

      expect(s.session.state.track?.title, 'two');
      expect(s.engine.calls, ['play']);
    });

    test('should keep the track already playing', () async {
      final s = _Session();
      await s.session.start(PlaybackQueue.startingAt([trackOf('live')], 0)!);
      await pumpEventQueue();

      s.restore();

      expect(s.session.state.track?.title, 'live');
      expect(s.session.state.status, PlaybackStatus.playing);
    });
  });
}
