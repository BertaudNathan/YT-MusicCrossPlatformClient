import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/player/domain/playback_queue.dart';

import '../player_fakes.dart';

void main() {
  final tracks = [trackOf('one'), trackOf('two'), trackOf('three')];

  test('should start at the chosen track', () {
    final queue = PlaybackQueue.startingAt(tracks, 1);

    expect(queue?.current.title, 'two');
    expect(queue?.tracks, tracks);
  });

  test('should refuse an empty queue or a missing track', () {
    expect(PlaybackQueue.startingAt(const [], 0), isNull);
    expect(PlaybackQueue.startingAt(tracks, 3), isNull);
    expect(PlaybackQueue.startingAt(tracks, -1), isNull);
  });

  test('should move to the next and previous tracks', () {
    final queue = PlaybackQueue.startingAt(tracks, 1)!;

    expect(queue.next()?.current.title, 'three');
    expect(queue.previous()?.current.title, 'one');
  });

  test('should stop at both ends', () {
    expect(PlaybackQueue.startingAt(tracks, 2)!.next(), isNull);
    expect(PlaybackQueue.startingAt(tracks, 0)!.previous(), isNull);
    expect(PlaybackQueue.startingAt(tracks, 2)!.hasNext, isFalse);
    expect(PlaybackQueue.startingAt(tracks, 0)!.hasPrevious, isFalse);
  });

  test('should not be changed by the caller list', () {
    final mutable = [...tracks];
    final queue = PlaybackQueue.startingAt(mutable, 0)!;

    mutable.clear();

    expect(queue.tracks, hasLength(3));
    expect(() => queue.tracks.add(trackOf('four')), throwsUnsupportedError);
  });

  group('Tracks to keep ready', () {
    final many = [for (var i = 0; i < 20; i++) trackOf('t$i')];
    List<String> titlesAround(int index) => PlaybackQueue.startingAt(
      many,
      index,
    )!.readyWindow().map((id) => id.value.replaceAll('_', '')).toList();

    test('should put the current track first, then the next ten', () {
      expect(titlesAround(0), [for (var i = 0; i <= 10; i++) 't$i']);
    });

    test('should keep the two previous tracks last', () {
      expect(titlesAround(5), [
        for (var i = 5; i <= 15; i++) 't$i',
        't4',
        't3',
      ]);
    });

    test('should stop at both ends of the queue', () {
      expect(titlesAround(19), ['t19', 't18', 't17']);
      expect(
        PlaybackQueue.startingAt(tracks, 0)!.readyWindow(),
        tracks.map((t) => t.id),
      );
    });

    test('should name each track once', () {
      final repeated = [trackOf('one'), trackOf('two'), trackOf('one')];

      final window = PlaybackQueue.startingAt(repeated, 1)!.readyWindow();

      expect(window, [repeated[1].id, repeated[0].id]);
    });
  });
}
