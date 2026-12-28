import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';

import '../player_fakes.dart';

PlaybackQueue _queue(List<String> names, int index) =>
    PlaybackQueue.startingAt([for (final n in names) trackOf(n)], index)!;

List<String> _titles(PlaybackQueue queue) => [
  for (final track in queue.tracks) track.title,
];

void main() {
  group('Editing', () {
    test('should play a track right after the current one', () {
      final queue = _queue(['a', 'b', 'c'], 0).playNext(trackOf('x'));

      expect(_titles(queue), ['a', 'x', 'b', 'c']);
      expect(queue.current.title, 'a');
    });

    test('should add a track at the end of the queue', () {
      final queue = _queue(['a', 'b'], 1).add(trackOf('x'));

      expect(_titles(queue), ['a', 'b', 'x']);
      expect(queue.current.title, 'b');
    });

    test('should hold the same track twice', () {
      final queue = _queue(['a', 'b'], 0).add(trackOf('a'));

      expect(_titles(queue), ['a', 'b', 'a']);
      expect(queue.entries.map((e) => e.key).toSet(), hasLength(3));
    });

    test('should remove a track and keep the current one', () {
      final queue = _queue(['a', 'b', 'c', 'd'], 2).removeAt(0)!.removeAt(2);

      expect(queue, isNotNull);
      expect(_titles(queue!), ['b', 'c']);
      expect(queue.current.title, 'c');
    });

    test('should not remove the current track or a missing one', () {
      final queue = _queue(['a', 'b'], 0);

      expect(queue.removeAt(0), isNull);
      expect(queue.removeAt(2), isNull);
      expect(queue.removeAt(-1), isNull);
    });

    test('should move a track and follow the current one', () {
      final queue = _queue(['a', 'b', 'c', 'd'], 1);

      expect(_titles(queue.move(3, 2)!), ['a', 'b', 'd', 'c']);
      final before = queue.move(0, 3)!;
      expect(_titles(before), ['b', 'c', 'd', 'a']);
      expect(before.current.title, 'b');
      expect(before.index, 0);
      final after = queue.move(3, 0)!;
      expect(_titles(after), ['d', 'a', 'b', 'c']);
      expect(after.index, 2);
    });

    test('should move the current track with its position', () {
      final queue = _queue(['a', 'b', 'c'], 0).move(0, 2)!;

      expect(_titles(queue), ['b', 'c', 'a']);
      expect(queue.current.title, 'a');
    });

    test('should refuse a move outside the queue', () {
      final queue = _queue(['a', 'b'], 0);

      expect(queue.move(0, 2), isNull);
      expect(queue.move(-1, 0), isNull);
    });

    test('should jump to a track of the queue', () {
      final queue = _queue(['a', 'b', 'c'], 0);

      expect(queue.jumpTo(2)?.current.title, 'c');
      expect(queue.jumpTo(3), isNull);
    });
  });

  group('Shuffle', () {
    test('should shuffle only the tracks to come', () {
      final names = [for (var i = 0; i < 12; i++) 't$i'];
      final queue = _queue(names, 3).shuffle(Random(1));

      expect(queue.shuffled, isTrue);
      expect(_titles(queue).take(4), ['t0', 't1', 't2', 't3']);
      expect(_titles(queue).skip(4), unorderedEquals(names.skip(4)));
      expect(_titles(queue).skip(4), isNot(names.skip(4)));
    });

    test('should restore the order from the current track', () {
      final names = [for (var i = 0; i < 12; i++) 't$i'];
      final shuffled = _queue(names, 3).shuffle(Random(1));
      final moved = shuffled.next()!.next()!;

      final restored = moved.unshuffle();

      expect(restored.shuffled, isFalse);
      expect(_titles(restored), names);
      expect(restored.current.title, moved.current.title);
    });

    test('should keep the edits made while shuffled', () {
      final shuffled = _queue([
        'a',
        'b',
        'c',
      ], 0).shuffle(Random(1)).playNext(trackOf('x')).add(trackOf('y'));
      final removed = shuffled.removeAt(
        shuffled.tracks.indexOf(
          shuffled.tracks.firstWhere((t) => t.title == 'b'),
        ),
      )!;

      expect(_titles(removed)[1], 'x');
      expect(_titles(removed.unshuffle()), ['a', 'x', 'c', 'y']);
    });

    test('should keep the modes when moving on', () {
      final queue = _queue([
        'a',
        'b',
        'c',
      ], 0).shuffle(Random(1)).withRepeat(PlaybackRepeat.all);

      final next = queue.next()!;

      expect(next.shuffled, isTrue);
      expect(next.repeat, PlaybackRepeat.all);
    });
  });

  group('Repeat', () {
    test('should not repeat by default', () {
      expect(_queue(['a'], 0).repeat, PlaybackRepeat.off);
    });

    test('should start over after the last track when repeating', () {
      final queue = _queue(['a', 'b'], 1).withRepeat(PlaybackRepeat.all);

      expect(queue.hasNext, isTrue);
      expect(queue.next()?.current.title, 'a');
      expect(
        queue
            .withRepeat(PlaybackRepeat.all)
            .jumpTo(0)!
            .previous()
            ?.current
            .title,
        'b',
      );
    });

    test('should not start over when repeating one track', () {
      final queue = _queue(['a', 'b'], 1).withRepeat(PlaybackRepeat.one);

      expect(queue.hasNext, isFalse);
      expect(queue.next(), isNull);
    });

    test('should keep the tracks around ready across the end', () {
      final queue = _queue([
        'a',
        'b',
        'c',
        'd',
      ], 3).withRepeat(PlaybackRepeat.all);

      expect(queue.readyWindow().map((id) => id.value[0]), [
        'd',
        'a',
        'b',
        'c',
      ]);
    });
  });
}
