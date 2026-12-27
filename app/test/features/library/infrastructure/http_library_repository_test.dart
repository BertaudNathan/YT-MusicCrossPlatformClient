import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/outbox/memory_outbox.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/library_id.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/domain/track_rating.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_library_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/outbox_track_ratings.dart';

import '../../auth/application/auth_fakes.dart';
import '../../search/infrastructure/fake_server.dart';
import '../application/library_fakes.dart';
import '../library_samples.dart';
import '../playlist_edit_steps.dart';
import '../playlist_samples.dart';

String get _fixture =>
    File('test/fixtures/library/library.json').readAsStringSync();

typedef _Setup = ({
  HttpLibraryRepository repository,
  MemoryKeptLibrary kept,
  OutboxTrackRatings ratings,
});

_Setup _on(FakeServer server, [List<PlaylistEdit> waiting = const []]) {
  final kept = MemoryKeptLibrary();
  final ratings = OutboxTrackRatings(kept, MemoryOutbox(), FakeClock());
  return (
    repository: HttpLibraryRepository(
      dioOn(server),
      kept,
      FakeClock(),
      ratings: ratings,
      edits: FakePlaylistEdits(waiting),
    ),
    kept: kept,
    ratings: ratings,
  );
}

Library _value(Result<Library, LibraryFailure> result) =>
    result.fold((value) => value, (f) => throw StateError(f.code));

LibraryFailure _failure(Result<Library, LibraryFailure> result) =>
    result.fold((_) => throw StateError('success'), (f) => f);

void main() {
  test('should ask the server for the account library', () async {
    final server = FakeServer(200, _fixture);

    await _on(server).repository.sync();

    expect(server.requests.single.path, '/v1/library');
  });

  test('should wait for the hundred pages of 5,000 liked tracks', () async {
    final server = FakeServer(200, _fixture);

    await _on(server).repository.sync();

    expect(server.requests.single.receiveTimeout, const Duration(minutes: 2));
  });

  test('should read the valid playlists and liked tracks in order', () async {
    final library = _value(
      await _on(FakeServer(200, _fixture)).repository.sync(),
    );

    expect(
      [for (final p in library.playlists) p.id.value],
      ['PLGfGJFH5ltY8', 'PLparty'],
    );
    expect(
      (library.playlists.first.trackCount, library.playlists.first.visibility),
      (42, PlaylistVisibility.private),
    );
    expect(library.playlists.last.artwork, isNull);
    expect(
      [for (final t in library.likedTracks) t.title],
      ['Get Lucky', 'Give Life Back to Music'],
    );
    final lucky = library.likedTracks.first;
    expect(lucky.id.kind, LibraryItemKind.track);
    expect(lucky.artists, const [Credit('Daft Punk')]);
    expect(lucky.duration, const Duration(minutes: 4, seconds: 8));
    expect(lucky.artwork, art);
    final bare = library.likedTracks.last;
    expect(bare.artists, isEmpty);
    expect((bare.duration, bare.artwork), (null, null));
  });

  test('should keep the likes not sent yet over the synced library', () async {
    final setup = _on(FakeServer(200, _fixture));
    final liked = LikedTrack(
      id: libraryIdOf(LibraryItemKind.track, 'aaaaaaaaaaa'),
      title: 'Nouveau',
    );
    await setup.ratings.rate(TrackRating(track: liked, liked: true));
    await setup.ratings.rate(TrackRating(track: getLucky, liked: false));

    final library = _value(await setup.repository.sync());

    expect(
      [for (final t in library.likedTracks) t.title],
      ['Nouveau', 'Give Life Back to Music'],
    );
    expect(describe(await setup.kept.watch().first), describe(library));
  });

  test('should keep the playlist edits not sent yet over it', () async {
    final setup = _on(FakeServer(200, _fixture), [
      PlaylistUpdate(id: running.id, draft: sampleDraft()),
      PlaylistDeletion(id: party.id, title: party.title),
    ]);

    final library = _value(await setup.repository.sync());

    expect([for (final p in library.playlists) p.title], ['Road trip']);
    expect(describe(await setup.kept.watch().first), describe(library));
  });

  test('should keep the library on the device, dated', () async {
    final setup = _on(FakeServer(200, _fixture));

    final synced = _value(await setup.repository.sync());

    final kept = await setup.repository.watch().first;
    expect(describe(kept), describe(synced));
    expect(kept!.syncedAt, testNow);
  });

  for (final (name, server, failure) in [
    (
      'offline',
      FakeServer.failing(DioExceptionType.connectionError),
      LibraryFailure.offline,
    ),
    (
      'timed out',
      FakeServer.failing(DioExceptionType.receiveTimeout),
      LibraryFailure.offline,
    ),
    (
      'signed out',
      FakeServer.failing(const SessionFailure()),
      LibraryFailure.signedOut,
    ),
    ('refused', FakeServer(401), LibraryFailure.signedOut),
    ('unavailable', FakeServer(502), LibraryFailure.unavailable),
    ('not configured', FakeServer(503), LibraryFailure.unavailable),
    ('broken', FakeServer(500), LibraryFailure.unexpected),
    (
      'malformed',
      FakeServer(200, '{"playlists": 3}'),
      LibraryFailure.unexpected,
    ),
  ]) {
    test('should fail and keep the previous library when $name', () async {
      final setup = _on(server);
      await setup.kept.keep(sampleLibrary);

      final result = await setup.repository.sync();

      expect(_failure(result), failure);
      expect(
        describe(await setup.repository.watch().first),
        describe(sampleLibrary),
      );
    });
  }
}
