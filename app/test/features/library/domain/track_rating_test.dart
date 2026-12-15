import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';

import '../library_samples.dart';

List<String> _liked(Library library) => [
  for (final track in library.likedTracks) track.title,
];

void main() {
  final library = Library(syncedAt: syncedAt, likedTracks: [getLucky]);

  test('should put a newly liked track first', () {
    final rated = library.rated([
      TrackRating(track: giveLifeBack, liked: true),
    ]);

    expect(_liked(rated), ['Give Life Back to Music', 'Get Lucky']);
    expect(rated.syncedAt, syncedAt);
  });

  test('should move a track liked again to the top, once', () {
    final both = Library(
      syncedAt: syncedAt,
      likedTracks: [giveLifeBack, getLucky],
    );

    final rated = both.rated([TrackRating(track: getLucky, liked: true)]);

    expect(_liked(rated), ['Get Lucky', 'Give Life Back to Music']);
  });

  test('should drop a track no longer liked', () {
    final rated = library.rated([TrackRating(track: getLucky, liked: false)]);

    expect(rated.likedTracks, isEmpty);
  });

  test('should apply the ratings in order, the last one winning', () {
    final rated = library.rated([
      TrackRating(track: giveLifeBack, liked: true),
      TrackRating(track: giveLifeBack, liked: false),
    ]);

    expect(_liked(rated), ['Get Lucky']);
  });

  test('should keep the playlists', () {
    final withPlaylists = Library(syncedAt: syncedAt, playlists: [running]);

    expect(withPlaylists.rated([]).playlists, [running]);
  });
}
