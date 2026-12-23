import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/library/domain/kept_playlist_images.dart';

import '../library_samples.dart';
import '../playlist_samples.dart';

/// Comportement attendu de toutes [KeptPlaylistImages].
void keptPlaylistImagesContract(Future<KeptPlaylistImages> Function() open) {
  test('should keep no image at first', () async {
    final kept = await open();

    expect(await kept.watch().first, isEmpty);
  });

  test('should give back the image kept for a playlist', () async {
    final kept = await open();

    await kept.keep(running.id, sampleImage());

    final images = await kept.watch().first;
    expect(images.keys, [running.id]);
    expect(images[running.id]?.bytes, samplePng);
    expect(images[running.id]?.mimeType, 'image/png');
  });

  test('should replace the image of a playlist', () async {
    final kept = await open();
    await kept.keep(running.id, sampleImage());

    await kept.keep(running.id, sampleImage(side: 2));

    final images = await kept.watch().first;
    expect(images, hasLength(1));
    expect(images[running.id]?.bytes, samplePngOf(2));
  });

  test('should tell its watchers about each change', () async {
    final kept = await open();
    final seen = <int>[];
    final watching = kept.watch().listen((images) => seen.add(images.length));
    addTearDown(watching.cancel);
    await pumpEventQueue();

    await kept.keep(running.id, sampleImage());
    await pumpEventQueue();
    await kept.forget(running.id);
    await pumpEventQueue();

    expect(seen, [0, 1, 0]);
  });
}
