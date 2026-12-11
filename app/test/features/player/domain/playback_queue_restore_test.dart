import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';

import '../player_fakes.dart';

List<QueueEntry> _entries(List<int> keys) => [
  for (final key in keys) QueueEntry(key: key, track: trackOf('track$key')),
];

void main() {
  group('restorePlaybackQueue', () {
    test('should give back the queue as it was saved', () {
      final queue = restorePlaybackQueue(
        entries: _entries([2, 0, 1]),
        index: 1,
        original: _entries([0, 1, 2]),
        repeat: PlaybackRepeat.all,
      )!;

      expect(queue.entries.map((e) => e.key), [2, 0, 1]);
      expect(queue.current.title, 'track0');
      expect(queue.shuffled, isTrue);
      expect(queue.repeat, PlaybackRepeat.all);
    });

    test('should give new places keys not used yet', () {
      final queue = restorePlaybackQueue(entries: _entries([4, 7]), index: 0)!;

      final added = queue.add(trackOf('new'));

      expect(added.entries.last.key, 8);
    });

    test('should turn shuffle off back to the saved order', () {
      final queue = restorePlaybackQueue(
        entries: _entries([1, 0]),
        index: 0,
        original: _entries([0, 1]),
      )!;

      expect(queue.unshuffle().entries.map((e) => e.key), [0, 1]);
    });

    test('should refuse an empty queue', () {
      expect(restorePlaybackQueue(entries: const [], index: 0), isNull);
    });

    test('should refuse a current track outside the queue', () {
      expect(restorePlaybackQueue(entries: _entries([0]), index: 1), isNull);
      expect(restorePlaybackQueue(entries: _entries([0]), index: -1), isNull);
    });

    test('should refuse two places with the same key', () {
      expect(restorePlaybackQueue(entries: _entries([0, 0]), index: 0), isNull);
    });

    test('should refuse an original order with other places', () {
      expect(
        restorePlaybackQueue(
          entries: _entries([0, 1]),
          index: 0,
          original: _entries([0, 2]),
        ),
        isNull,
      );
      expect(
        restorePlaybackQueue(
          entries: _entries([0, 1]),
          index: 0,
          original: _entries([0, 0]),
        ),
        isNull,
      );
    });
  });
}
