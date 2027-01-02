import 'dart:async';

import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_source.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';

/// Paroles inventées, en deux couplets : aucune œuvre n'entre dans le dépôt.
final sampleLyrics = Lyrics(
  lines: const ['A made-up line', 'Another one', '', 'A second verse'],
  source: 'Source: Example',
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
