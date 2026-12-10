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
}
