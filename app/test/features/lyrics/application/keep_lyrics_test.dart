import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/lyrics/application/keep_lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';

import '../../auth/application/auth_fakes.dart';
import '../lyrics_fakes.dart';

final LyricsTrackId _one = lyricsIdOf('5NV6Rdv1a3I');
final LyricsTrackId _two = lyricsIdOf('IluRBvnYMoY');

void main() {
  late FakeLyricsSource source;
  late FakeLyricsStore store;
  late KeepLyrics keep;

  setUp(() {
    source = FakeLyricsSource();
    store = FakeLyricsStore();
    keep = KeepLyrics(
      source: source,
      store: store,
      clock: FakeClock(),
      languageCode: 'fr',
    );
  });

  test('should keep the lyrics of each track, asked once', () async {
    await Future.wait([
      keep({_one, _two}),
      keep({_one, _two}),
    ]);

    expect(source.asked, [(_one.value, 'fr'), (_two.value, 'fr')]);
    expect(store.kept, {_one: sampleLyrics, _two: sampleLyrics});
  });

  test('should remember that a track has no lyrics', () async {
    source.outcome = const Err(LyricsFailure.none);

    await keep({_one});
    await keep({_one});

    expect(source.asked, hasLength(1));
    expect(store.kept, {_one: null});
  });

  for (final failure in [
    LyricsFailure.offline,
    LyricsFailure.unavailable,
    LyricsFailure.signedOut,
  ]) {
    test('should stop, and try later, when ${failure.code}', () async {
      source.outcome = Err(failure);
      await keep({_one, _two});
      expect(source.asked, hasLength(1));

      source.outcome = Success(sampleLyrics);
      await keep({_one, _two});

      expect(store.kept.keys, {_one, _two});
    });
  }

  test('should not insist on an answer it cannot read', () async {
    source.outcome = const Err(LyricsFailure.unexpected);

    await keep({_one, _two});
    await keep({_one, _two});

    expect(source.asked, hasLength(2));
    expect(store.kept, isEmpty);
  });

  test('should keep nothing once closed', () async {
    source.hold = Completer();
    final pass = keep({_one, _two});
    await pumpEventQueue();

    keep.close();
    source.hold!.complete();
    await pass;

    expect(source.asked, hasLength(1));
    expect(store.kept, isEmpty);
  });

  test('should try again after a failed write', () async {
    store.failing = true;
    await keep({_one});

    store.failing = false;
    await keep({_one});

    expect(store.kept.keys, {_one});
  });
}
