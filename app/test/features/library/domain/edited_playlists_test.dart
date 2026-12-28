import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/edited_playlists.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';

import '../library_samples.dart';
import '../playlist_samples.dart';

void main() {
  final update = PlaylistUpdate(id: running.id, draft: sampleDraft());
  final deletion = PlaylistDeletion(id: running.id, title: running.title);

  test('should rename a playlist of the library in its place', () {
    final library = sampleLibrary.edited([update]);

    final [renamed, other] = library.playlists;
    expect((renamed.id, renamed.title), (running.id, 'Road trip'));
    expect(renamed.visibility, PlaylistVisibility.unlisted);
    expect((renamed.trackCount, renamed.artwork), (42, art));
    expect(other.title, 'Soirée');
    expect(library.likedTracks, sampleLibrary.likedTracks);
    expect(library.syncedAt, syncedAt);
  });

  test('should take a deleted playlist out of the library', () {
    final library = sampleLibrary.edited([update, deletion]);

    expect([for (final p in library.playlists) p.title], ['Soirée']);
  });

  test('should describe an open playlist as edited, tracks kept', () {
    final details = samplePlaylist.edited([update]);

    expect(details?.playlist.title, 'Road trip');
    expect(details?.description, 'For the car');
    expect(details?.tracks, samplePlaylist.tracks);
    expect(details?.syncedAt, syncedAt);
  });

  test('should leave another playlist as it is', () {
    final other = PlaylistDeletion(id: party.id, title: party.title);

    expect(
      describePlaylist(samplePlaylist.edited([other])),
      describePlaylist(samplePlaylist),
    );
  });

  test('should have no open playlist left once deleted', () {
    expect(samplePlaylist.edited([deletion]), isNull);
  });

  test('should count an added track in the library, name kept', () {
    final library = sampleLibrary.edited([update, _addition(newTrack)]);

    final renamed = library.playlists.first;
    expect((renamed.title, renamed.trackCount), ('Road trip', 43));
  });

  test('should put an added track at the end of the open playlist', () {
    final details = samplePlaylist.edited([_addition(newTrack)]);

    expect(details?.tracks, [...samplePlaylist.tracks, newTrack]);
    expect(details?.playlist.trackCount, 43);
    expect(details?.description, 'Le dimanche');
  });

  test('should not add twice a track the playlist already has', () {
    final details = samplePlaylist.edited([_addition(luckyInPlaylist)]);

    expect(describePlaylist(details), describePlaylist(samplePlaylist));
  });

  test('should remove a track and count it out', () {
    final edits = [_removal(luckyInPlaylist)];

    final details = samplePlaylist.edited(edits);
    expect(_titles(details), [giveInPlaylist.title]);
    expect(details?.playlist.trackCount, 41);
    expect(sampleLibrary.edited(edits).playlists.first.trackCount, 41);
  });

  test('should only remove the last copies of a track', () {
    final details = _with([luckyInPlaylist, giveInPlaylist, luckyInPlaylist]);

    final edited = details.edited([_removal(luckyInPlaylist, keep: 1)]);

    expect(_titles(edited), [luckyInPlaylist.title, giveInPlaylist.title]);
    expect(edited?.playlist.trackCount, 41);
  });

  test('should only remove the copy asked for', () {
    final first = onRow(luckyInPlaylist, 'a');
    final last = onRow(luckyInPlaylist, 'c');
    final details = _with([first, giveInPlaylist, last]);

    final edited = details.edited([_removal(first)]);

    expect(edited?.tracks, [giveInPlaylist, last]);
    expect(edited?.edited([_removal(first)])?.tracks, edited?.tracks);
  });

  test('should move one copy, also after another one', () {
    final [a, b, c] = [
      for (final row in ['a', 'b', 'c']) onRow(luckyInPlaylist, row),
    ];
    final details = _with([a, b, c]);

    expect(details.edited([_move(c, a)])?.tracks, [a, c, b]);
    expect(details.edited([_move(a, c)])?.tracks, [b, c, a]);
    expect(details.edited([_move(b, null)])?.tracks, [b, a, c]);
  });

  test('should not count out a track the playlist no longer has', () {
    final details = samplePlaylist.edited([_removal(newTrack)]);

    expect(describePlaylist(details), describePlaylist(samplePlaylist));
  });

  test('should apply additions and removals in order', () {
    final details = samplePlaylist.edited([
      _addition(newTrack),
      _removal(newTrack),
    ]);

    expect(describePlaylist(details), describePlaylist(samplePlaylist));
  });

  for (final (moved, after, expected) in [
    (newTrack, null, 'NLG'),
    (newTrack, luckyInPlaylist, 'LNG'),
    (luckyInPlaylist, newTrack, 'GNL'),
    (luckyInPlaylist, giveInPlaylist, 'GLN'),
    (luckyInPlaylist, null, 'LGN'),
  ]) {
    test('should move ${moved.title} after ${after?.title}', () {
      final details = _with([luckyInPlaylist, giveInPlaylist, newTrack]);

      final edited = details.edited([_move(moved, after)]);

      final initials = {
        luckyInPlaylist.id: 'L',
        giveInPlaylist.id: 'G',
        newTrack.id: 'N',
      };
      expect([for (final t in edited!.tracks) initials[t.id]].join(), expected);
      expect(edited.playlist.trackCount, 42);
    });
  }

  test('should not move a track whose place is gone', () {
    for (final edit in [
      _move(luckyInPlaylist, newTrack),
      _move(newTrack, luckyInPlaylist),
    ]) {
      final details = samplePlaylist.edited([edit]);

      expect(describePlaylist(details), describePlaylist(samplePlaylist));
    }
  });
}

PlaylistAddition _addition(PlaylistTrack track) =>
    PlaylistAddition(id: running.id, title: running.title, track: track);

PlaylistRemoval _removal(PlaylistTrack track, {int keep = 0}) =>
    PlaylistRemoval(
      id: running.id,
      title: running.title,
      track: track,
      keep: keep,
    );

PlaylistMove _move(PlaylistTrack track, PlaylistTrack? after) => PlaylistMove(
  id: running.id,
  title: running.title,
  track: track,
  after: after?.row,
);

PlaylistDetails _with(List<PlaylistTrack> tracks) =>
    PlaylistDetails(playlist: running, syncedAt: syncedAt, tracks: tracks);

List<String>? _titles(PlaylistDetails? details) =>
    details == null ? null : [for (final track in details.tracks) track.title];
