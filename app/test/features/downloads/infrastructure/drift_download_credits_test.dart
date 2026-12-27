import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/drift_download_credits.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/drift_download_store.dart';
import 'package:ytmusic_client/features/library/infrastructure/account_track_rows.dart';

import '../download_samples.dart';

/// Titre téléchargé avant que le serveur ne connaisse ses crédits : le nom de
/// la chaîne, sans page ni album (ADR 0027).
final DownloadTrack _bare = DownloadTrack(
  id: getLucky.id,
  title: getLucky.title,
  artists: const [Credit('Daft Punk - Topic')],
);

void main() {
  late SpaceDatabase db;
  late DriftDownloadStore store;
  late DriftDownloadCredits credits;

  setUp(() {
    db = SpaceDatabase(NativeDatabase.memory());
    store = DriftDownloadStore(db);
    credits = DriftDownloadCredits(db);
  });
  tearDown(() => db.close());

  Future<void> like({List<Credit>? artists, Credit? album}) => db
      .into(db.likedTrackEntries)
      .insertOnConflictUpdate(
        LikedTrackEntriesCompanion.insert(
          videoId: getLucky.id.value,
          position: 0,
          title: getLucky.title,
          artists: creditsJson(artists ?? getLucky.artists),
          album: Value(albumJson(album)),
        ),
      );

  Future<DownloadTrack> kept() async => (await store.all()).single.track;

  test('should take the pages a liked track has since received', () async {
    await store.save([downloadOf(_bare, status: DownloadStatus.done)]);
    await like(album: getLucky.album);

    expect(await credits.complete(), isTrue);

    expect((await kept()).artists, getLucky.artists);
    expect((await kept()).album, getLucky.album);
    expect((await store.all()).single.status, DownloadStatus.done);
  });

  test('should take them from a playlist too', () async {
    await store.save([downloadOf(_bare)]);
    await db
        .into(db.playlistTrackEntries)
        .insert(
          PlaylistTrackEntriesCompanion.insert(
            playlistId: 'PL1',
            position: 0,
            videoId: getLucky.id.value,
            title: getLucky.title,
            artists: creditsJson(getLucky.artists),
            album: Value(albumJson(getLucky.album)),
          ),
        );

    await credits.complete();

    expect((await kept()).artists, getLucky.artists);
    expect((await kept()).album, getLucky.album);
  });

  test('should never lose what the download already has', () async {
    await store.save([downloadOf(getLucky)]);
    await like(artists: _bare.artists);

    expect(await credits.complete(), isFalse);

    expect((await kept()).artists, getLucky.artists);
    expect((await kept()).album, getLucky.album);
  });

  test('should tell when the library changes, not the downloads', () async {
    var changes = 0;
    final watching = credits.sourceChanges.listen((_) => changes++);
    await store.save([downloadOf(_bare)]);
    await pumpEventQueue();
    expect(changes, 0);

    await like();
    await pumpEventQueue();

    expect(changes, 1);
    await watching.cancel();
  });
}
