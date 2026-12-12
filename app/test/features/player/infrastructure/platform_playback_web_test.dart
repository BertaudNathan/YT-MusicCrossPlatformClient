import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/access_token_source.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/player/domain/playback_failure.dart';
import 'package:ytmusic_client/features/player/domain/stream_resolver.dart';
import 'package:ytmusic_client/features/player/domain/track_id.dart';
import 'package:ytmusic_client/features/player/infrastructure/platform_playback_web.dart';

void main() {
  test('should refuse every track on the web', () async {
    final playback = openPlatformPlayback(_NoTokens(), () => AudioQuality.high);
    final track = TrackId.create('khnokW3Mw24')
        .fold((id) => id, (f) => throw StateError(f.code));

    final resolved = await playback.resolver.resolve(track);
    final loaded = await playback.engine.load(
      StreamSource(uri: Uri.parse('https://x.test'), headers: const {}),
    );

    expect(resolved.fold((_) => null, (f) => f), PlaybackFailure.unsupported);
    expect(loaded.fold((_) => null, (f) => f), PlaybackFailure.unsupported);
  });

  test('should keep a silent engine', () async {
    const engine = SilentEngine();

    await engine.play();
    await engine.pause();
    await engine.seek(Duration.zero);
    await engine.stop();
    await engine.dispose();
    playbackRelease();

    expect(await engine.playing.isEmpty, isTrue);
    expect(await engine.position.isEmpty, isTrue);
    expect(await engine.completed.isEmpty, isTrue);
    expect(await engine.failures.isEmpty, isTrue);
  });
}

void playbackRelease() => preparePlayback();

final class _NoTokens implements AccessTokenSource {
  @override
  Future<Result<String, Failure>> accessToken() => throw UnimplementedError();

  @override
  Future<Result<String, Failure>> renewAfterRejection(String rejected) =>
      throw UnimplementedError();
}
