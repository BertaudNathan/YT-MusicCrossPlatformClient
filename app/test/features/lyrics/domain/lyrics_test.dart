import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';

void main() {
  test('should accept a YouTube track only', () {
    expect(
      LyricsTrackId.create('4D7u5KF7SP8').fold((id) => id.value, (_) => null),
      '4D7u5KF7SP8',
    );
    for (final raw in ['', 'short', '../../../ab', '4D7u5KF7SP8x']) {
      expect(
        LyricsTrackId.create(raw).fold((_) => null, (failure) => failure),
        LyricsFailure.unexpected,
      );
    }
  });

  test('should compare track ids by value', () {
    final one = LyricsTrackId.create('4D7u5KF7SP8');
    final same = LyricsTrackId.create('4D7u5KF7SP8');

    expect(one.fold((id) => id, (_) => null), same.fold((id) => id, (_) => 0));
  });

  test('should not let its lines change', () {
    final lines = [const LyricsLine('A made-up line')];
    final lyrics = Lyrics(lines: lines);
    lines.clear();

    expect(lyrics.lines.single.text, 'A made-up line');
    expect(lyrics.lines.clear, throwsUnsupportedError);
  });

  test('should find the line sung at a position', () {
    final lyrics = Lyrics(
      lines: const [
        LyricsLine('One', start: Duration(seconds: 10)),
        LyricsLine('Two', start: Duration(seconds: 20)),
        LyricsLine('Two again', start: Duration(seconds: 20)),
      ],
    );

    expect(lyrics.timed, isTrue);
    for (final (seconds, line) in [
      (0, null),
      (10, 0),
      (19, 0),
      (20, 2),
      (99, 2),
    ]) {
      expect(lyrics.lineAt(Duration(seconds: seconds)), line);
    }
  });

  test('should have no current line without times', () {
    final lyrics = Lyrics(lines: const [LyricsLine('One')]);

    expect(lyrics.timed, isFalse);
    expect(lyrics.lineAt(const Duration(seconds: 9)), isNull);
  });
}
