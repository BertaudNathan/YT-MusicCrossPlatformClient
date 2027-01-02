import 'dart:async';

import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_source.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_store.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';

/// Paroles inventées, en deux couplets : aucune œuvre n'entre dans le dépôt.
final sampleLyrics = Lyrics(
  lines: plainLines(['A made-up line', 'Another one', '', 'A second verse']),
  source: 'Source: Example',
);

List<LyricsLine> plainLines(List<String> texts) => [
  for (final text in texts) LyricsLine(text),
];

/// `L0`, `L1`… : une ligne toutes les dix secondes, à partir de la dixième.
Lyrics timedLyrics(int count) => Lyrics(
  lines: [
    for (var i = 0; i < count; i++)
      LyricsLine('L$i', start: Duration(seconds: 10 * (i + 1))),
  ],
);

LyricsTrackId lyricsIdOf(String raw) =>
    LyricsTrackId.create(raw)
        .fold((id) => id, (failure) => throw StateError(failure.code));

/// Paroles en mémoire : chaque demande attend [hold], s'il y en a un, puis
/// rend la réponse prévue pour le titre, ou [outcome].
final class FakeLyricsSource implements LyricsSource {
  Result<Lyrics, LyricsFailure> outcome = Success(sampleLyrics);
  Completer<void>? hold;
  final asked = <(String, String)>[];

  @override
  Future<Result<Lyrics, LyricsFailure>> of(
    LyricsTrackId track, {
    required String languageCode,
  }) async {
    asked.add((track.value, languageCode));
    final answer = outcome;
    await hold?.future;
    return answer;
  }
}

/// Paroles gardées en mémoire ; `null` pour un titre sans paroles.
final class FakeLyricsStore implements LyricsStore {
  final kept = <LyricsTrackId, Lyrics?>{};
  bool failing = false;

  @override
  Future<Result<Lyrics, LyricsFailure>?> of(
    LyricsTrackId track,
    DateTime now,
  ) async {
    if (failing) throw StateError('closed');
    if (!kept.containsKey(track)) return null;
    final lyrics = kept[track];
    return lyrics == null ? const Err(LyricsFailure.none) : Success(lyrics);
  }

  @override
  Future<Set<LyricsTrackId>> settled(DateTime now) async => {...kept.keys};

  @override
  Future<void> keep(LyricsTrackId track, Lyrics? lyrics, DateTime at) async {
    if (failing) throw StateError('closed');
    kept[track] = lyrics;
  }
}
