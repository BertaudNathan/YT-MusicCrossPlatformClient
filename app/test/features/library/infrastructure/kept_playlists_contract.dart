import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlists.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';

import '../library_samples.dart';

/// Comportement attendu de toutes [KeptPlaylists].
void keptPlaylistsContract(Future<KeptPlaylists> Function() open) {
  test('should keep no playlist at first', () async {
    final kept = await open();

    expect(await kept.watch(running.id).first, isNull);
  });

  test('should give back the playlist kept, tracks in order', () async {
    final kept = await open();

    await kept.keep(samplePlaylist);

    expect(
      describePlaylist(await kept.watch(running.id).first),
      describePlaylist(samplePlaylist),
    );
    expect(await kept.watch(party.id).first, isNull);
  });

  test('should keep a track listed twice', () async {
    final kept = await open();
    final twice = PlaylistDetails(
      playlist: running,
      syncedAt: syncedAt,
      tracks: [luckyInPlaylist, luckyInPlaylist],
    );

    await kept.keep(twice);

    expect((await kept.watch(running.id).first)!.tracks, hasLength(2));
  });

  test('should replace the whole playlist at each sync', () async {
    final kept = await open();
    await kept.keep(samplePlaylist);
    final later = PlaylistDetails(
      playlist: running,
      syncedAt: syncedAt.add(const Duration(hours: 1)),
      tracks: [giveInPlaylist],
    );

    await kept.keep(later);

    expect(
      describePlaylist(await kept.watch(running.id).first),
      describePlaylist(later),
    );
  });

  test('should forget a playlist that no longer exists', () async {
    final kept = await open();
    await kept.keep(samplePlaylist);

    await kept.forget(running.id);

    expect(await kept.watch(running.id).first, isNull);
  });

  test('should tell the watchers about a new version', () async {
    final kept = await open();
    final seen = <String>[];
    final watching = kept
        .watch(running.id)
        .listen((details) => seen.add(describePlaylist(details)));
    addTearDown(watching.cancel);
    await pumpEventQueue();

    await kept.keep(samplePlaylist);
    await pumpEventQueue();
    await kept.forget(running.id);
    await pumpEventQueue();

    expect(seen.first, 'none');
    expect(seen, contains(describePlaylist(samplePlaylist)));
    expect(seen.last, 'none');
  });
}
