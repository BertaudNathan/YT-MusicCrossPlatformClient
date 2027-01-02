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
    final lines = ['A made-up line'];
    final lyrics = Lyrics(lines: lines);
    lines.clear();

    expect(lyrics.lines, ['A made-up line']);
    expect(() => lyrics.lines.add('x'), throwsUnsupportedError);
  });
}
