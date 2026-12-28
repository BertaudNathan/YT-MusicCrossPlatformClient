import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_controller.dart';

import '../../../core/routing/router_harness.dart';
import '../player_fakes.dart';
import 'player_harness.dart';

void main() {
  test('should open playback at the quality of the moment', () {
    AudioQuality Function()? asked;
    var current = AudioQuality.low;
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(
          () => InitialAuthController(Authenticated(otherAccount)),
        ),
        playbackOpenerProvider.overrideWithValue((_, quality) {
          asked = quality;
          return (resolver: FakeResolver(), engine: FakeEngine());
        }),
        currentAudioQualityProvider.overrideWith((ref) => current),
      ],
    );
    addTearDown(container.dispose);

    container.read(playbackSessionProvider);

    expect(asked?.call(), AudioQuality.low);
    current = AudioQuality.high;
    container.invalidate(currentAudioQualityProvider);
    expect(asked?.call(), AudioQuality.high);
  });
}
