import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/application/queue_actions.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';
import 'package:ytmusic_client/features/player/domain/queued_track.dart';

import '../player_fakes.dart';

final class _Session {
  new() {
    addTearDown(session.close);
  }

  final engine = FakeEngine();
  final resolver = FakeResolver();
  late final session = PlaybackSession(resolver, engine);

  Future<void> start(int index) async {
    await session.start(PlaybackQueue.startingAt(_tracks, index)!);
    await pumpEventQueue();
  }

  PlaybackQueue get queue => session.state.queue!;

  List<String> get titles => [for (final t in queue.tracks) t.title];

  String? get title => session.state.track?.title;
}

final List<QueuedTrack> _tracks = [
  trackOf('one'),
  trackOf('two'),
  trackOf('three'),
];

void main() {
  group('Adding', () {
    test('should play a track next', () async {
      final s = _Session();
      await s.start(0);

      await s.session.playNext(trackOf('extra'));
      await s.session.next();

      expect(s.title, 'extra');
    });

    test('should add a track at the end', () async {
      final s = _Session();
      await s.start(0);

      await s.session.addToQueue(trackOf('extra'));

      expect(s.titles, ['one', 'two', 'three', 'extra']);
      expect(s.title, 'one');
    });

    test('should play the added track when nothing plays', () async {
      final s = _Session();

      await s.session.addToQueue(trackOf('extra'));
      await pumpEventQueue();

      expect(s.title, 'extra');
      expect(s.resolver.asked, [trackOf('extra').id.value]);
    });

    test('should keep the tracks to come ready after a change', () async {
      final s = _Session();
      await s.start(0);

      await s.session.addToQueue(trackOf('extra'));

      expect(s.resolver.kept.last, s.queue.readyWindow());
      expect(s.resolver.kept.last, contains(trackOf('extra').id));
    });
  });

  group('Arranging', () {
    test('should remove a track to come', () async {
      final s = _Session();
      await s.start(0);

      s.session.removeFromQueue(1);

      expect(s.titles, ['one', 'three']);
      expect(s.engine.loaded, hasLength(1));
    });

    test('should move a track without stopping the current one', () async {
      final s = _Session();
      await s.start(0);

      s.session.moveInQueue(2, 1);

      expect(s.titles, ['one', 'three', 'two']);
      expect(s.engine.loaded, hasLength(1));
    });

    test('should play a track chosen in the queue', () async {
      final s = _Session();
      await s.start(0);

      await s.session.jumpTo(2);

      expect(s.title, 'three');
    });
  });

  group('Modes', () {
    test('should shuffle and restore the queue', () async {
      final s = _Session();
      await s.start(0);

      s.session.toggleShuffle(Random(2));
      expect(s.queue.shuffled, isTrue);

      s.session.toggleShuffle(Random(2));
      expect(s.queue.shuffled, isFalse);
      expect(s.titles, ['one', 'two', 'three']);
    });

    test('should cycle through the repeat modes', () async {
      final s = _Session();
      await s.start(0);
      final modes = <PlaybackRepeat>[];

      for (var i = 0; i < 3; i++) {
        s.session.cycleRepeat();
        modes.add(s.queue.repeat);
      }

      expect(modes, [
        PlaybackRepeat.all,
        PlaybackRepeat.one,
        PlaybackRepeat.off,
      ]);
    });

    test('should replay the track when repeating it', () async {
      final s = _Session();
      await s.start(1);
      s.session.cycleRepeat();
      s.session.cycleRepeat();
      s.engine.calls.clear();

      s.engine.completions.add(null);
      await pumpEventQueue();

      expect(s.title, 'two');
      expect(s.engine.calls, ['seek 0', 'play']);
    });

    test('should start the queue over when repeating it', () async {
      final s = _Session();
      await s.start(2);
      s.session.cycleRepeat();

      s.engine.completions.add(null);
      await pumpEventQueue();

      expect(s.title, 'one');
    });
  });

  test(
    'should not loop over failing tracks when repeating the queue',
    () async {
      final s = _Session();
      for (final track in _tracks) {
        s.resolver.failing[track.id.value] = PlaybackFailure.unavailable;
      }

      await s.session.start(
        PlaybackQueue.startingAt(_tracks, 0)!.withRepeat(PlaybackRepeat.all),
      );
      await pumpEventQueue();

      expect(s.resolver.asked, hasLength(3));
      expect(s.session.state.status, PlaybackStatus.paused);
    },
  );
}
