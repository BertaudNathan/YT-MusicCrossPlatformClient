import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/library/application/open_playlist.dart';
import 'package:ytmusic_client/features/library/application/sync_library.dart';
import 'package:ytmusic_client/features/library/application/watch_library.dart';
import 'package:ytmusic_client/features/library/domain/library_failure.dart';

import '../library_samples.dart';
import 'library_fakes.dart';

void main() {
  test('should watch the library kept on the device', () async {
    final repository = FakeLibraryRepository(kept: sampleLibrary);

    final seen = await WatchLibrary(repository)().first;

    expect(seen, same(sampleLibrary));
  });

  test('should sync the library with the account', () async {
    final repository = FakeLibraryRepository(
      next: const Err(LibraryFailure.offline),
    );

    final result = await SyncLibrary(repository)();

    expect(repository.syncs, 1);
    expect(result, isA<Err<Object, LibraryFailure>>());
  });

  group('playlist', playlistUseCases);
}

void playlistUseCases() {
  test('should watch a playlist kept on the device', () async {
    final repository = FakePlaylistRepository(kept: [samplePlaylist]);

    final seen = await WatchPlaylist(repository)(running.id).first;

    expect(seen, same(samplePlaylist));
  });

  test('should sync a playlist with the account', () async {
    final repository = FakePlaylistRepository(
      next: const Err(LibraryFailure.notFound),
    );

    final result = await SyncPlaylist(repository)(running.id);

    expect(repository.synced, [running.id]);
    expect(result, isA<Err<Object, LibraryFailure>>());
  });
}
