import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';

import '../library_samples.dart';

void main() {
  const day = Duration(hours: 24);

  for (final (name, age, recent) in [
    ('just synced', Duration.zero, true),
    ('a little under a day', day - const Duration(seconds: 1), true),
    ('a day', day, false),
    // L'heure de l'appareil a reculé : l'âge n'est pas connu.
    ('in the future', const Duration(seconds: -1), false),
  ]) {
    test('should be recent or not: $name', () {
      final now = syncedAt.add(age);

      expect(samplePlaylist.isRecent(now, within: day), recent);
    });
  }

  test('should not be recent when its copies cannot be told apart', () {
    PlaylistDetails of(List<PlaylistTrack> tracks) =>
        PlaylistDetails(playlist: running, syncedAt: syncedAt, tracks: tracks);

    final known = [onRow(luckyInPlaylist, 'a'), onRow(luckyInPlaylist, 'b')];
    final unknown = [luckyInPlaylist, luckyInPlaylist];

    expect(of(known).isRecent(syncedAt, within: day), isTrue);
    expect(of(unknown).isRecent(syncedAt, within: day), isFalse);
  });
}
