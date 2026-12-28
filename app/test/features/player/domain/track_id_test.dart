import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';

void main() {
  test('should accept a YouTube video id', () {
    final id = TrackId.create('khnokW3Mw24');

    expect(id, isA<Success<TrackId, PlaybackFailure>>());
    expect(id.fold((id) => id.value, (f) => f.code), 'khnokW3Mw24');
  });

  for (final raw in [
    '',
    'khnokW3Mw2',
    'khnokW3Mw245',
    'khnokW3Mw/4',
    '../x/y/z/a',
  ]) {
    test('should refuse "$raw"', () {
      expect(
        TrackId.create(raw),
        const Err<TrackId, PlaybackFailure>(PlaybackFailure.invalidTrack),
      );
    });
  }

  test('should compare ids by value', () {
    TrackId id(String raw) =>
        TrackId.create(raw).fold((id) => id, (f) => throw StateError(f.code));

    expect(id('khnokW3Mw24'), id('khnokW3Mw24'));
    expect(id('khnokW3Mw24').hashCode, id('khnokW3Mw24').hashCode);
    expect(id('khnokW3Mw24'), isNot(id('ZBR2G-iI3-I')));
    expect(id('khnokW3Mw24').toString(), 'TrackId(khnokW3Mw24)');
  });
}
