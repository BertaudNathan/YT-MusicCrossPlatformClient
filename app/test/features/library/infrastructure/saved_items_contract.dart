import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';

import '../library_samples.dart';

List<String> _titles(List<SavedItem> items) => [
  for (final item in items) item.title,
];

/// Comportement attendu de tout [SavedItems].
void savedItemsContract(Future<SavedItems> Function() open) {
  test('should keep nothing at first', () async {
    expect(await (await open()).watch().first, isEmpty);
  });

  test('should give back the items saved, latest first', () async {
    final saved = await open();

    await saved.save(savedAlbum);
    await saved.save(savedArtist);

    final items = await saved.watch().first;
    expect(_titles(items), ['Daft Punk', 'Random Access Memories']);
    final album = items.last;
    expect(album.id, savedAlbum.id);
    expect(album.subtitle, 'Daft Punk');
    expect(album.artwork, savedAlbum.artwork);
    expect(album.savedAt, savedAlbum.savedAt);
  });

  test('should keep an item once, saved again on top', () async {
    final saved = await open();
    await saved.save(savedAlbum);
    await saved.save(savedArtist);

    await saved.save(
      savedAlbum.copyWith(savedAt: savedArtist.savedAt.add(_minute)),
    );

    expect(_titles(await saved.watch().first), [
      'Random Access Memories',
      'Daft Punk',
    ]);
  });

  test('should forget an item removed', () async {
    final saved = await open();
    await saved.save(savedAlbum);
    await saved.save(savedArtist);

    await saved.remove(savedAlbum.id);

    expect(_titles(await saved.watch().first), ['Daft Punk']);
  });

  test('should tell the watchers about each change', () async {
    final saved = await open();
    final seen = <List<String>>[];
    final watching = saved.watch().listen((items) => seen.add(_titles(items)));
    addTearDown(watching.cancel);
    await pumpEventQueue();

    await saved.save(savedArtist);
    await pumpEventQueue();
    await saved.remove(savedArtist.id);
    await pumpEventQueue();

    expect(seen, [
      <String>[],
      ['Daft Punk'],
      <String>[],
    ]);
  });
}

const _minute = Duration(minutes: 1);
