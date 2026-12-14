import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/kept_library.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';

import '../library_samples.dart';

/// Comportement attendu de toute [KeptLibrary].
void keptLibraryContract(Future<KeptLibrary> Function() open) {
  test('should keep no library at first', () async {
    final kept = await open();

    expect(await kept.watch().first, isNull);
  });

  test('should give back the library kept, in order', () async {
    final kept = await open();

    await kept.keep(sampleLibrary);

    expect(describe(await kept.watch().first), describe(sampleLibrary));
  });

  test('should replace the whole library at each sync', () async {
    final kept = await open();
    await kept.keep(sampleLibrary);
    final later = Library(
      syncedAt: syncedAt.add(const Duration(hours: 1)),
      playlists: [party],
    );

    await kept.keep(later);

    expect(describe(await kept.watch().first), describe(later));
  });

  test('should tell the watchers about a new library', () async {
    final kept = await open();
    final seen = <Object>[];
    final watching = kept.watch().listen((l) => seen.add(describe(l)));
    addTearDown(watching.cancel);
    await pumpEventQueue();

    await kept.keep(sampleLibrary);
    await pumpEventQueue();

    expect(seen.first, 'none');
    expect(seen.last, describe(sampleLibrary));
  });
}
