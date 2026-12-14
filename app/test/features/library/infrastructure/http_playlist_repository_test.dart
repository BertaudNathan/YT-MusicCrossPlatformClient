import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_playlist_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlists.dart';

import '../../auth/application/auth_fakes.dart';
import '../../search/infrastructure/fake_server.dart';
import '../library_samples.dart';

String get _fixture =>
    File('test/fixtures/library/playlist.json').readAsStringSync();

typedef _Setup = ({
  HttpPlaylistRepository repository,
  MemoryKeptPlaylists kept,
});

_Setup _on(FakeServer server) {
  final kept = MemoryKeptPlaylists();
  return (
    repository: HttpPlaylistRepository(dioOn(server), kept, FakeClock()),
    kept: kept,
  );
}

PlaylistDetails _value(Result<PlaylistDetails, LibraryFailure> result) =>
    result.fold((value) => value, (f) => throw StateError(f.code));

LibraryFailure _failure(Result<PlaylistDetails, LibraryFailure> result) =>
    result.fold((_) => throw StateError('success'), (f) => f);

void main() {
  test('should ask the server for the playlist', () async {
    final server = FakeServer(200, _fixture);

    await _on(server).repository.sync(running.id);

    expect(server.requests.single.path, '/v1/playlists/PLGfGJFH5ltY8');
  });

  test('should read the playlist and its valid tracks in order', () async {
    final details = _value(
      await _on(FakeServer(200, _fixture)).repository.sync(running.id),
    );

    final playlist = details.playlist;
    expect((playlist.id, playlist.title), (running.id, 'Pour courir'));
    expect(
      (playlist.trackCount, playlist.visibility, playlist.artwork),
      (42, PlaylistVisibility.private, art),
    );
    expect(
      [for (final t in details.tracks) t.title],
      ['Get Lucky', 'Give Life Back to Music', 'Get Lucky'],
    );
    final lucky = details.tracks.first;
    expect(lucky.artists, const [Credit('Daft Punk')]);
    expect(
      (lucky.duration, lucky.artwork),
      (const Duration(seconds: 248), art),
    );
  });

  test('should keep the playlist on the device, dated', () async {
    final setup = _on(FakeServer(200, _fixture));

    final synced = _value(await setup.repository.sync(running.id));

    final kept = await setup.repository.watch(running.id).first;
    expect(describePlaylist(kept), describePlaylist(synced));
    expect(kept!.syncedAt, testNow);
  });

  test('should forget a playlist that no longer exists', () async {
    final setup = _on(FakeServer(404));
    await setup.kept.keep(samplePlaylist);

    final result = await setup.repository.sync(running.id);

    expect(_failure(result), LibraryFailure.notFound);
    expect(await setup.repository.watch(running.id).first, isNull);
  });

  for (final (name, server, failure) in [
    (
      'offline',
      FakeServer.failing(DioExceptionType.connectionError),
      LibraryFailure.offline,
    ),
    ('refused', FakeServer(401), LibraryFailure.signedOut),
    ('unavailable', FakeServer(502), LibraryFailure.unavailable),
    ('broken', FakeServer(500), LibraryFailure.unexpected),
    ('malformed', FakeServer(200, '{"tracks": 3}'), LibraryFailure.unexpected),
    (
      'another playlist',
      FakeServer(200, _fixture.replaceAll('PLGfGJFH5ltY8', 'PLother')),
      LibraryFailure.unexpected,
    ),
  ]) {
    test('should fail and keep the previous playlist when $name', () async {
      final setup = _on(server);
      await setup.kept.keep(samplePlaylist);

      final result = await setup.repository.sync(running.id);

      expect(_failure(result), failure);
      expect(
        describePlaylist(await setup.repository.watch(running.id).first),
        describePlaylist(samplePlaylist),
      );
    });
  }
}
