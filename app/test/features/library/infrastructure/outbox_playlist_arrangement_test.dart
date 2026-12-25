import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlist_images.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlists.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_playlist_edits.dart';

import '../../auth/application/auth_fakes.dart';
import '../library_samples.dart';
import '../playlist_edit_steps.dart';

/// Retirer et déplacer les titres d'une playlist (US-PLAYLIST-03).
final class _Device {
  final outbox = MemoryOutbox();
  final library = MemoryKeptLibrary();
  final playlists = MemoryKeptPlaylists();
  final images = MemoryKeptPlaylistImages();

  late final edits = OutboxPlaylistEdits(outbox, FakeClock(), (
    library: library,
    playlists: playlists,
    images: images,
  ));

  static Future<_Device> withSamples() async {
    final device = _Device();
    await device.library.keep(sampleLibrary);
    await device.playlists.keep(samplePlaylist);
    return device;
  }

  Future<List<String>> tracks() async => [
    for (final t in (await playlists.watch(running.id).first)!.tracks) t.title,
  ];
}

void main() {
  test('should remove the track on the device at once and queue it', () async {
    final device = await _Device.withSamples();

    await device.edits.remove(running, luckyInPlaylist, keep: 1);
    await device.edits.remove(running, luckyInPlaylist);

    expect(await device.tracks(), [giveInPlaylist.title]);
    final [first, second] = await device.edits.pending();
    final removal = first as PlaylistRemoval;
    expect(
      (removal.id, removal.title, removal.track.id, removal.keep),
      (running.id, 'Pour courir', luckyInPlaylist.id, 1),
    );
    expect((second as PlaylistRemoval).keep, 0);
  });

  test('should let a removed track be added again, in order', () async {
    final device = await _Device.withSamples();
    await device.edits.add(running, newTrack);
    await device.edits.remove(running, newTrack);

    expect(await device.edits.add(running, newTrack), isTrue);

    expect(
      [for (final edit in await device.edits.pending()) edit.runtimeType],
      [PlaylistAddition, PlaylistRemoval, PlaylistAddition],
    );
    expect(await device.tracks(), contains(newTrack.title));
  });

  test('should forget a refused removal of a track added again', () async {
    final device = await _Device.withSamples();
    await device.edits.remove(running, luckyInPlaylist);
    final [refused] = await device.outbox.pending();
    await device.outbox.markFailed(refused.id);

    expect(await device.edits.add(running, luckyInPlaylist), isTrue);

    // Réessayée plus tard, elle retirerait le titre remis.
    final [left] = await device.outbox.watch().first;
    expect(left.operation, playlistAdditionOperation);
  });

  test('should move the track on the device at once and queue it', () async {
    final device = await _Device.withSamples();

    await device.edits.move(
      running,
      luckyInPlaylist,
      after: giveInPlaylist.row,
    );

    expect(await device.tracks(), [
      giveInPlaylist.title,
      luckyInPlaylist.title,
    ]);
    final [edit] = await device.edits.pending();
    final move = edit as PlaylistMove;
    expect(
      (move.track.id, move.after),
      (luckyInPlaylist.id, giveInPlaylist.row),
    );
  });

  test('should only send the last of moves in a row', () async {
    final device = await _Device.withSamples();
    await device.edits.move(
      running,
      luckyInPlaylist,
      after: giveInPlaylist.row,
    );

    await device.edits.move(running, luckyInPlaylist, after: null);

    final [edit] = await device.edits.pending();
    expect((edit as PlaylistMove).after, isNull);
    expect(await device.tracks(), [
      luckyInPlaylist.title,
      giveInPlaylist.title,
    ]);
  });

  test('should keep a move that a later one relies on', () async {
    final device = await _Device.withSamples();
    await device.edits.move(
      running,
      luckyInPlaylist,
      after: giveInPlaylist.row,
    );
    await device.edits.move(
      running,
      giveInPlaylist,
      after: luckyInPlaylist.row,
    );

    await device.edits.move(running, luckyInPlaylist, after: null);

    expect(await device.edits.pending(), hasLength(3));
  });

  test('should tell the copies of a track apart', () async {
    final device = await _Device.withSamples();
    final [a, b, c] = [
      for (final row in ['a', 'b', 'c']) onRow(luckyInPlaylist, row),
    ];
    await device.playlists.keep(
      PlaylistDetails(playlist: running, syncedAt: syncedAt, tracks: [a, b, c]),
    );
    await device.edits.move(running, a, after: c.row);
    await device.edits.move(running, b, after: null);
    await device.edits.remove(running, b);

    final open = await device.playlists.watch(running.id).first;
    expect([for (final t in open!.tracks) t.row], [c.row, a.row]);
    expect(
      [
        for (final edit in await device.edits.pending())
          (edit as PlaylistTrackEdit).track.row,
      ],
      [a.row, b.row, b.row],
    );
  });

  test('should only forget the refused changes of the same copy', () async {
    final device = await _Device.withSamples();
    final [a, b] = [onRow(luckyInPlaylist, 'a'), onRow(luckyInPlaylist, 'b')];
    await device.edits.remove(running, a);
    await device.edits.remove(running, b);
    for (final change in await device.outbox.pending()) {
      await device.outbox.markFailed(change.id);
    }

    await device.edits.remove(running, b);

    expect(
      [for (final change in await device.outbox.watch().first) change.failed],
      [true, false],
    );
  });

  test('should not add a track with its row in another playlist', () async {
    final device = await _Device.withSamples();

    await device.edits.add(running, onRow(newTrack, 'elsewhere'));

    final [edit] = await device.edits.pending();
    expect((edit as PlaylistAddition).track.rowId, isNull);
    final open = await device.playlists.watch(running.id).first;
    expect(open!.tracks.last.rowId, isNull);
  });

  test('should queue a whole arrangement, in order, shown at once', () async {
    final device = await _Device.withSamples();
    PlaylistRemoval removal(PlaylistTrack track) =>
        PlaylistRemoval(id: running.id, title: running.title, track: track);
    await device.edits.add(running, newTrack);

    await device.edits.arrange([
      removal(luckyInPlaylist),
      PlaylistMove(
        id: running.id,
        title: running.title,
        track: newTrack,
        after: null,
      ),
      removal(newTrack),
      removal(newTrack),
    ]);

    expect(await device.tracks(), [giveInPlaylist.title]);
    expect(
      [for (final change in await device.outbox.pending()) change.operation],
      [
        playlistAdditionOperation,
        playlistRemovalOperation,
        playlistMoveOperation,
        playlistRemovalOperation,
        playlistRemovalOperation,
      ],
    );
  });

  test('should add several tracks, but not those already there', () async {
    final device = await _Device.withSamples();

    final added = await device.edits.addAll(running, [
      luckyInPlaylist,
      newTrack,
      newTrack,
    ]);

    expect(added, 1);
    expect(await device.tracks(), [
      luckyInPlaylist.title,
      giveInPlaylist.title,
      newTrack.title,
    ]);
    expect(await device.edits.pending(), hasLength(1));
  });

  test('should read nothing from an unreadable arrangement', () {
    const track = '"track":{"videoId":"dQw4w9WgXcQ","title":"B"}';
    PlaylistEdit? read(String operation, String payload) => playlistEditOf(
      PendingChange(
        id: 'x',
        operation: operation,
        target: '${running.id.value}/${newTrack.id.value}',
        payload: payload,
        createdAt: testNow,
      ),
    );

    expect(
      read('playlist.remove', '{"playlist":"A",$track,"keep":0}'),
      isNotNull,
    );
    for (final payload in [
      'no json',
      '{"playlist":"A","keep":0}',
      '{"playlist":"A",$track}',
      '{"playlist":"A",$track,"keep":-1}',
    ]) {
      expect(read('playlist.remove', payload), isNull);
    }
    expect(
      read('playlist.move', '{"playlist":"A",$track,"after":null}'),
      isNotNull,
    );
    expect(read('playlist.move', '{"playlist":"A",$track}'), isNull);
    expect(
      read('playlist.move', '{"playlist":"A",$track,"after":{"videoId":"x"}}'),
      isNull,
    );
  });
}
