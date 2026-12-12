import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/presentation/play_results.dart';

import '../application/search_fakes.dart';

void main() {
  final tracks = sampleResults.whereType<TrackResult>().toList();

  test('should keep only songs and videos, in order', () {
    final queue = queueFrom(sampleResults, tracks.last);

    expect(queue.tracks.map((t) => t.title), ['Instant Crush', 'Digital Love']);
    expect(queue.index, 1);
  });

  test('should carry what the player shows', () {
    final queue = queueFrom(sampleResults, tracks.first);
    final track = queue.tracks.first;

    expect(track.id.value, 'khnokW3Mw24');
    expect(track.artists.map((a) => a.name), [
      'Daft Punk',
      'Julian Casablancas',
    ]);
    expect(track.album?.pageId, 'MPREb_K8qWMWVqXGi');
    expect(track.duration, const Duration(minutes: 5, seconds: 38));
    expect(queue.index, 0);
  });
}
