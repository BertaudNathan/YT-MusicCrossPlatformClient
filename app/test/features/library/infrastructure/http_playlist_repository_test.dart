import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';
import 'package:ytmusic_client/features/library/domain/playlist_details.dart';
import 'package:ytmusic_client/features/library/domain/playlist_edits.dart';
import 'package:ytmusic_client/features/library/infrastructure/http_playlist_repository.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_kept_playlists.dart';

import '../../auth/application/auth_fakes.dart';
import '../../search/infrastructure/fake_server.dart';
import '../application/library_fakes.dart';
import '../library_samples.dart';
import '../playlist_samples.dart';

String get _fixture =>
    File('test/fixtures/library/playlist.json').readAsStringSync();

typedef _Setup = ({
  HttpPlaylistRepository repository,
  MemoryKeptPlaylists kept,
});

_Setup _on(FakeServer server, [List<PlaylistEdit> waiting = const []]) {
  final kept = MemoryKeptPlaylists();
  return (
    repository: HttpPlaylistRepository(
      dioOn(server),
      kept,
      FakeClock(),
      FakePlaylistEdits(waiting),
    ),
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
    expect(details.description, 'Le dimanche');
    expect(
      (playlist.trackCount, playlist.visibility, playlist.artwork),
      (42, PlaylistVisibility.private, art),
    );
    expect(
      [for (final t in details.tracks) t.title],
      ['Get Lucky', 'Give Life Back to Music', 'Get Lucky'],
    );
    expect(
      [for (final t in details.tracks) t.rowId?.value],
      ['UEx1', 'UEx3', 'UEx4'],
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

  test('should share a sync already running', () async {
    final server = FakeServer(200, _fixture);
    final setup = _on(server);

    await Future.wait([
      setup.repository.sync(running.id),
      setup.repository.sync(running.id),
    ]);
    expect(server.requests, hasLength(1));

    await setup.repository.sync(running.id);
    expect(server.requests, hasLength(2));
  });

  test('should tell a recent playlist from an old or unknown one', () async {
    final setup = _on(FakeServer(200, _fixture));
    Future<bool> recent(Duration within) =>
        setup.repository.isRecent(running.id, within: within);
    const minute = Duration(minutes: 1);

    expect(await recent(minute), isFalse);
    final syncing = setup.repository.sync(running.id);
    expect(await recent(minute), isFalse);
    await syncing;

    expect(await recent(minute), isTrue);
    expect(await recent(Duration.zero), isFalse);
  });

  test('should not know the description an older server leaves out', () async {
    final body = jsonDecode(_fixture) as Map<String, Object?>
      ..remove('description');

    final server = FakeServer(200, jsonEncode(body));

    final details = _value(await _on(server).repository.sync(running.id));
    expect(details.description, isNull);
  });

  test('should keep an update not sent yet over the synced playlist', () async {
    final setup = _on(FakeServer(200, _fixture), [
      PlaylistUpdate(id: running.id, draft: sampleDraft()),
    ]);

    final details = _value(await setup.repository.sync(running.id));

    expect(details.playlist.title, 'Road trip');
    final kept = await setup.kept.watch(running.id).first;
    expect(kept?.playlist.title, 'Road trip');
  });

  test('should not bring back a playlist whose deletion is waiting', () async {
    final setup = _on(FakeServer(200, _fixture), [
      PlaylistDeletion(id: running.id, title: running.title),
    ]);

    final result = await setup.repository.sync(running.id);

    expect(_failure(result), LibraryFailure.notFound);
    expect(await setup.kept.watch(running.id).first, isNull);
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
