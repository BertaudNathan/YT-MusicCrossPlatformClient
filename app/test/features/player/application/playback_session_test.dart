import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

import '../player_fakes.dart';

final class _Session {
  new() {
    session.events.listen(events.add);
    addTearDown(session.close);
  }

  final engine = FakeEngine();
  final resolver = FakeResolver();
  late final session = PlaybackSession(resolver, engine);
  final events = <PlaybackEvent>[];

  Future<void> start(int index) async {
    await session.start(PlaybackQueue.startingAt(_tracks, index)!);
    await pumpEventQueue();
  }

  String? get title => session.state.track?.title;
}

final List<QueuedTrack> _tracks = [
  trackOf('one'),
  trackOf('two'),
  trackOf('three'),
];

void main() {
  group('Starting', () {
    test('should resolve, load and play the chosen track', () async {
      final s = _Session();

      await s.start(1);

      expect(s.resolver.asked, ['two________']);
      expect(s.engine.loaded.single.path, '/two________');
      expect(s.session.state.status, PlaybackStatus.playing);
      expect(s.session.state.duration, const Duration(minutes: 5));
      expect(s.title, 'two');
    });

    test('should tell when a track starts', () async {
      final s = _Session();

      await s.start(0);

      expect(s.events, [isA<TrackStarted>()]);
      expect((s.events.single as TrackStarted).track.title, 'one');
    });

    test('should keep the tracks around the current one ready', () async {
      final s = _Session();

      await s.start(1);
      await s.session.next();

      expect(s.resolver.kept, [
        [_tracks[1].id, _tracks[2].id, _tracks[0].id],
        [_tracks[2].id, _tracks[1].id, _tracks[0].id],
      ]);
    });

    test('should show the track as loading first', () async {
      final s = _Session();
      final states = <PlaybackStatus>[];
      s.session.states.listen((state) => states.add(state.status));

      await s.start(0);

      expect(states.first, PlaybackStatus.loading);
      expect(states.last, PlaybackStatus.playing);
    });
  });

  group('Controls', () {
    test('should pause and resume', () async {
      final s = _Session();
      await s.start(0);

      await s.session.toggle();
      expect(s.session.state.status, PlaybackStatus.paused);
      await s.session.toggle();

      expect(s.session.state.status, PlaybackStatus.playing);
    });

    test('should seek within the track', () async {
      final s = _Session();
      await s.start(0);

      await s.session.seek(const Duration(seconds: 42));

      expect(s.engine.calls, contains('seek 42'));
      expect(s.session.state.position, const Duration(seconds: 42));
    });

    test('should skip forward from the current position', () async {
      final s = _Session();
      await s.start(0);
      await s.session.seek(const Duration(seconds: 42));

      await s.session.seekBy(const Duration(seconds: 5));

      expect(s.engine.calls.last, 'seek 47');
    });

    test('should not skip back before the start of the track', () async {
      final s = _Session();
      await s.start(0);
      await s.session.seek(const Duration(seconds: 2));

      await s.session.seekBy(const Duration(seconds: -5));

      expect(s.engine.calls.last, 'seek 0');
    });

    test('should not skip forward past the end of the track', () async {
      final s = _Session();
      await s.start(0);
      await s.session.seek(const Duration(minutes: 4, seconds: 58));

      await s.session.seekBy(const Duration(seconds: 5));

      expect(s.engine.calls.last, 'seek 300');
    });

    test('should not skip when nothing plays', () async {
      final s = _Session();

      await s.session.seekBy(const Duration(seconds: 5));

      expect(s.engine.calls, isEmpty);
    });

    test('should go to the next track', () async {
      final s = _Session();
      await s.start(0);

      await s.session.next();

      expect(s.title, 'two');
    });

    test('should show the next track as playing', () async {
      final s = _Session();
      await s.start(0);

      await s.session.next();

      expect(s.session.state.status, PlaybackStatus.playing);
    });

    test('should go back to the previous track at its start', () async {
      final s = _Session();
      await s.start(1);
      s.engine.positionChanges.add(const Duration(seconds: 2));

      await s.session.previous();

      expect(s.title, 'one');
    });

    test('should restart the track after its first seconds', () async {
      final s = _Session();
      await s.start(1);
      s.engine.positionChanges.add(const Duration(seconds: 4));

      await s.session.previous();

      expect(s.title, 'two');
      expect(s.engine.calls, contains('seek 0'));
    });

    test('should restart the first track on previous', () async {
      final s = _Session();
      await s.start(0);

      await s.session.previous();

      expect(s.title, 'one');
      expect(s.engine.calls, contains('seek 0'));
    });

    test('should ignore next on the last track', () async {
      final s = _Session();
      await s.start(2);

      await s.session.next();

      expect(s.title, 'three');
      expect(s.resolver.asked, hasLength(1));
    });
  });

  group('Moving on', () {
    test('should play the next track when one ends', () async {
      final s = _Session();
      await s.start(0);

      s.engine.completions.add(null);
      await pumpEventQueue();

      expect(s.title, 'two');
      expect(s.session.state.status, PlaybackStatus.playing);
    });

    test('should stop after the last track', () async {
      final s = _Session();
      await s.start(2);

      s.engine.completions.add(null);
      await pumpEventQueue();

      expect(s.title, 'three');
      expect(s.session.state.status, PlaybackStatus.paused);
    });
  });

  group('Failures', () {
    test('should report a failing track and play the next one', () async {
      final s = _Session();
      s.resolver.failing['one________'] = PlaybackFailure.unavailable;

      await s.start(0);

      final failed = s.events.first as TrackFailed;
      expect(failed.track.title, 'one');
      expect(failed.failure, PlaybackFailure.unavailable);
      expect(s.title, 'two');
      expect(s.session.state.status, PlaybackStatus.playing);
    });

    test('should skip a track whose stream does not load', () async {
      final s = _Session();
      s.engine.loadOutcome = const Err(PlaybackFailure.unexpected);

      await s.start(2);

      expect(s.events.single, isA<TrackFailed>());
      expect(s.session.state.status, PlaybackStatus.paused);
      expect(s.engine.calls, contains('stop'));
    });

    test('should move on when the stream breaks while playing', () async {
      final s = _Session();
      s.resolver.onDevice.add('two________');
      await s.start(0);

      s.engine.failureEvents.add(PlaybackFailure.offline);
      await pumpEventQueue();

      expect(
        s.events.whereType<TrackFailed>().single.failure,
        PlaybackFailure.offline,
      );
      expect(s.title, 'two');
    });

    test('should stop at once where playback is not possible', () async {
      final s = _Session();
      for (final track in _tracks) {
        s.resolver.failing[track.id.value] = PlaybackFailure.unsupported;
      }

      await s.start(0);

      expect(s.events, hasLength(1));
      expect(s.resolver.asked, hasLength(1));
      expect(s.session.state.status, PlaybackStatus.paused);
    });

    test('should apply only the latest choice', () async {
      final s = _Session();

      final first = s.session.start(PlaybackQueue.startingAt(_tracks, 0)!);
      final second = s.session.start(PlaybackQueue.startingAt(_tracks, 2)!);
      await Future.wait([first, second]);
      await pumpEventQueue();

      expect(s.title, 'three');
      expect(s.engine.loaded.map((uri) => uri.path), ['/three______']);
    });
  });

  test('should release the engine when closed', () async {
    final s = _Session();

    await s.session.close();

    expect(s.engine.calls, contains('dispose'));
  });
}
