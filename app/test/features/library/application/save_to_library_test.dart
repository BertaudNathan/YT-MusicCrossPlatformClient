import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/application/save_to_library.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_saved_items.dart';

import '../../auth/application/auth_fakes.dart';
import '../library_samples.dart';

void main() {
  late MemorySavedItems saved;
  late FakeClock clock;

  setUp(() {
    saved = MemorySavedItems();
    clock = FakeClock();
  });

  test('should save an item now, even offline', () async {
    await SaveToLibrary(saved, clock)(
      id: savedAlbum.id,
      title: 'Random Access Memories',
      subtitle: 'Daft Punk',
      artwork: art,
    );

    final [item] = await WatchSavedItems(saved)().first;
    expect(item.id, savedAlbum.id);
    expect(item.subtitle, 'Daft Punk');
    expect(item.artwork, art);
    expect(item.savedAt, clock.now());
  });

  test('should remove an item from the library', () async {
    await saved.save(savedAlbum);

    await RemoveFromLibrary(saved)(savedAlbum.id);

    expect(await WatchSavedItems(saved)().first, isEmpty);
  });
}
