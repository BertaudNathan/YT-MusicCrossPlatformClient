import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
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
}
