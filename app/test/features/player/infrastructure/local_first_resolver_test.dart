import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/local_tracks.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';
import 'package:ytmusic_client/features/player/infrastructure/local_first_resolver.dart';

import '../player_fakes.dart';

final class _Audio implements LocalAudio {
  const new();

  @override
  String get contentType => 'audio/webm';

  @override
  int get length => 3;

  @override
  Stream<Uint8List> read(int start, int end) => const Stream.empty();
}

final class _Tracks implements LocalTracks {
  new(this.available);

  @override
  final Set<TrackId> available;
  LocalAudio? audio = const _Audio();

  @override
  Future<LocalAudio?> audioOf(TrackId track) async => audio;
}

void main() {
  final kept = trackOf('kept').id;
  final remote = trackOf('remote').id;
  final relay = FakeResolver();
  final tracks = _Tracks({kept});
  var offline = false;
  final resolver = LocalFirstResolver(tracks, relay, offline: () => offline);
  setUp(() {
    relay.asked.clear();
    offline = false;
  });

  test('should read a downloaded track without asking the server', () async {
    final audio = await resolver.resolve(kept);

    expect(audio, isA<Success<PlayableAudio, PlaybackFailure>>());
    expect(audio.fold((a) => a, (_) => null), isA<LocalAudio>());
    expect(relay.asked, isEmpty);
  });

  test('should stream the other tracks', () async {
    final audio = await resolver.resolve(remote);

    expect(audio.fold((a) => a, (_) => null), isA<StreamSource>());
  });

  test('should stream a downloaded track whose file is lost', () async {
    tracks.audio = null;

    final audio = await resolver.resolve(kept);

    expect(audio.fold((a) => a, (_) => null), isA<StreamSource>());
  });

  test('should ask the server nothing while offline', () async {
    offline = true;

    final audio = await resolver.resolve(remote);

    expect(audio.fold((_) => null, (f) => f), PlaybackFailure.offline);
    expect(relay.asked, isEmpty);
    expect(resolver.canPlay(remote), isFalse);
    expect(resolver.canPlay(kept), isTrue);
  });

  test('should prepare on the server only what is not downloaded', () {
    resolver.keepReady([kept, remote]);

    expect(relay.kept.last, [remote]);
  });
}
