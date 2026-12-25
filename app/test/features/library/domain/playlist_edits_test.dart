import 'package:flutter_test/flutter_test.dart';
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
}

PlaylistAddition _addition(PlaylistTrack track) =>
    PlaylistAddition(id: running.id, title: running.title, track: track);
