import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/drift_download_artworks.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/drift_download_store.dart';

import '../download_samples.dart';

final Uint8List _image = Uint8List.fromList([1, 2, 3]);

void main() {
  late SpaceDatabase db;
  late DriftDownloadStore store;
  late DriftDownloadArtworks artworks;

  setUp(() {
    db = SpaceDatabase(NativeDatabase.memory());
    store = DriftDownloadStore(db);
    artworks = DriftDownloadArtworks(db);
  });
  tearDown(() => db.close());

  test('should keep everything a track shows, artists included', () async {
    await store.save([downloadOf(getLucky)]);

    final kept = (await store.all()).single;

    expect(kept.status, DownloadStatus.waiting);
    expect(kept.requestedAt, requested);
    expect(kept.track.id, getLucky.id);
    expect(kept.track.title, getLucky.title);
    expect(kept.track.artists, getLucky.artists);
    expect(kept.track.album, getLucky.album);
    expect(kept.track.duration, getLucky.duration);
    expect(kept.track.artwork, getLucky.artwork);
  });

  test('should list the last request first, in track order', () async {
    // Un album : même heure pour tous, dans l'ordre de l'album.
    await store.save([downloadOf(getLucky), downloadOf(giveLife)]);
    expect((await store.all()).map((d) => d.id), [getLucky.id, giveLife.id]);

    await store.save([downloadOf(giveLife, minutes: 1)]);
    expect((await store.all()).map((d) => d.id), [giveLife.id, getLucky.id]);
  });

  test('should mark a download, unless it was removed', () async {
    await store.save([downloadOf(getLucky)]);

    await store.mark(getLucky.id, DownloadStatus.done);
    await store.mark(giveLife.id, DownloadStatus.done);

    final kept = await store.all();
    expect(
      [for (final d in kept) (d.id, d.status)],
      [(getLucky.id, DownloadStatus.done)],
    );
  });

  test('should remember when a track was last played', () async {
    final at = requested.add(const Duration(hours: 1));
    await store.save([downloadOf(getLucky)]);
    expect((await store.all()).single.playedAt, isNull);

    await store.markPlayed(getLucky.id, at);
    await store.mark(getLucky.id, DownloadStatus.done);

    expect((await store.all()).single.playedAt, at);
  });

  test('should tell about each change', () async {
    final seen = <int>[];
    final watching = store.watch().listen((d) => seen.add(d.length));
    await pumpEventQueue();
    await store.save([downloadOf(getLucky)]);
    await pumpEventQueue();
    await store.remove({getLucky.id});
    await pumpEventQueue();
    await watching.cancel();

    expect(seen, [0, 1, 0]);
  });

  test('should drop only the images no download shows any more', () async {
    final cover = getLucky.artwork!.uri;
    final photo = getLucky.artists.first.artwork!.uri;
    await store.save([downloadOf(getLucky), downloadOf(giveLife)]);
    await artworks.keep(cover, _image);
    await artworks.keep(photo, _image);

    // Même pochette que l'autre titre, mais la photo n'est qu'à lui.
    await store.remove({getLucky.id});
    expect(await artworks.watch().first, {cover});
    expect(await artworks.imageOf(cover), _image);
    expect(await artworks.imageOf(photo), isNull);

    await store.remove({giveLife.id});
    expect(await artworks.watch().first, isEmpty);
  });

  test('should ignore a row it cannot trust', () async {
    await store.save([downloadOf(getLucky), downloadOf(giveLife)]);
    await db
        .update(db.downloadEntries)
        .replace(
          DownloadEntriesCompanion.insert(
            videoId: getLucky.id.value,
            title: 'x',
            artists: '[]',
            artwork: const Value('http://evil.test/a.png'),
            status: 'unknown',
            requestedAt: requested.toIso8601String(),
          ),
        );

    expect((await store.all()).map((d) => d.id), [giveLife.id]);
  });
}
