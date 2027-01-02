import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/infrastructure/database/space_database.dart';
import 'package:ytmusic_client/features/downloads/infrastructure/drift_download_store.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';
import 'package:ytmusic_client/features/lyrics/infrastructure/drift_lyrics_store.dart';

import '../../downloads/download_samples.dart';
import '../lyrics_fakes.dart';

final LyricsTrackId _track = lyricsIdOf(getLucky.id.value);
final _asked = DateTime.utc(2027, 1, 2);

void main() {
  late SpaceDatabase db;
  late DriftLyricsStore store;

  setUp(() async {
    db = SpaceDatabase(NativeDatabase.memory());
    store = DriftLyricsStore(db);
    await DriftDownloadStore(db).save([downloadOf(getLucky)]);
  });
  tearDown(() => db.close());

  Future<Lyrics?> read() async {
    final kept = await store.of(_track, _asked);
    return kept?.fold<Lyrics?>((lyrics) => lyrics, (_) => null);
  }

  test('should know nothing of a track never asked', () async {
    expect(await store.of(_track, _asked), isNull);
    expect(await store.settled(_asked), isEmpty);
  });

  test('should read back the lines, their times and the source', () async {
    final lyrics = Lyrics(
      lines: const [
        LyricsLine('One', start: Duration.zero),
        LyricsLine('', start: Duration(milliseconds: 1500)),
        LyricsLine('Two', start: Duration(seconds: 2)),
      ],
      source: 'Source: Example',
    );

    await store.keep(_track, lyrics, _asked);

    final kept = await read();
    expect(
      [for (final line in kept!.lines) (line.text, line.start)],
      [for (final line in lyrics.lines) (line.text, line.start)],
    );
    expect(kept.source, 'Source: Example');
    expect(await store.settled(_asked), {_track});
  });

  test('should keep lyrics without times', () async {
    await store.keep(_track, sampleLyrics, _asked);

    expect((await read())?.timed, isFalse);
    expect((await read())?.lines, hasLength(4));
  });

  test('should ask again after a month for a track without lyrics', () async {
    await store.keep(_track, null, _asked);

    final soon = _asked.add(const Duration(days: 29));
    final later = _asked.add(const Duration(days: 31));
    expect(
      await store.of(_track, soon),
      isA<Err<Lyrics, LyricsFailure>>().having(
        (e) => e.failure,
        'failure',
        LyricsFailure.none,
      ),
    );
    expect(await store.settled(soon), {_track});
    expect(await store.of(_track, later), isNull);
    expect(await store.settled(later), isEmpty);
  });

  test('should forget the lyrics with the download', () async {
    await store.keep(_track, sampleLyrics, _asked);

    await DriftDownloadStore(db).remove({getLucky.id});

    expect(await db.select(db.downloadLyricsEntries).get(), isEmpty);
  });

  test('should keep nothing for a download removed meanwhile', () async {
    await DriftDownloadStore(db).remove({getLucky.id});

    await store.keep(_track, sampleLyrics, _asked);

    expect(await db.select(db.downloadLyricsEntries).get(), isEmpty);
  });

  test('should ask again for what it cannot read', () async {
    for (final damaged in ['{', '[]', '{"lines": [], "source": null}']) {
      await db
          .into(db.downloadLyricsEntries)
          .insertOnConflictUpdate(
            DownloadLyricsEntriesCompanion.insert(
              videoId: _track.value,
              lyrics: Value(damaged),
              askedAt: _asked.toIso8601String(),
            ),
          );

      expect(await store.of(_track, _asked), isNull);
    }
  });
}
