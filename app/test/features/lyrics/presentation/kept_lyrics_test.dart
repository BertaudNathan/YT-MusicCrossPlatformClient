import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/domain/download_settings.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/downloads/domain/download.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_track_id.dart';
import 'package:ytmusic_client/features/lyrics/presentation/lyrics_keeper_provider.dart';
import 'package:ytmusic_client/features/lyrics/presentation/lyrics_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';

import '../../../core/routing/router_harness.dart';
import '../../downloads/download_fakes.dart';
import '../../downloads/download_samples.dart';
import '../../player/player_fakes.dart';
import '../../settings/settings_fakes.dart';
import '../lyrics_fakes.dart';

final class _App {
  new({bool lyrics = true, List<Download>? downloads})
    : downloads = FakeDownloadStore(
        downloads ??
            [
              downloadOf(getLucky, status: DownloadStatus.done),
              downloadOf(giveLife),
            ],
      ) {
    container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWith(
          () => InitialAuthController(const Unauthenticated()),
        ),
        lyricsSourceProvider.overrideWithValue(source),
        lyricsStoreProvider.overrideWithValue(store),
        downloadStoreProvider.overrideWithValue(this.downloads),
        settingsStoreProvider.overrideWithValue(FakeSettingsStore()),
        initialDownloadSettingsProvider.overrideWithValue(
          const DownloadSettings().withLyrics(on: lyrics),
        ),
        connectivityStatusProvider.overrideWith(
          (ref) => Stream.value(ConnectivityStatus.online),
        ),
        playbackOpenerProvider.overrideWithValue(
          (_, _) => (resolver: FakeResolver(), engine: FakeEngine()),
        ),
      ],
    );
    addTearDown(container.dispose);
  }

  final source = FakeLyricsSource();
  final store = FakeLyricsStore();
  final FakeDownloadStore downloads;
  late final ProviderContainer container;

  Future<void> run() async {
    container.listen(lyricsKeeperProvider('fr'), (_, _) {});
    await pumpEventQueue();
  }
}

final LyricsTrackId _done = lyricsIdOf(getLucky.id.value);
final LyricsTrackId _waiting = lyricsIdOf(giveLife.id.value);

void main() {
  test('should keep the lyrics of a track once it is downloaded', () async {
    final app = _App();
    await app.run();
    expect(app.store.kept.keys, {_done});

    await app.downloads.mark(giveLife.id, DownloadStatus.done);
    await pumpEventQueue();

    expect(app.store.kept.keys, {_done, _waiting});
  });

  test('should ask for no lyrics when told not to', () async {
    final app = _App(lyrics: false);
    await app.run();
    expect(app.source.asked, isEmpty);

    await app.container
        .read(downloadSettingsProvider.notifier)
        .chooseLyrics(on: true);
    await pumpEventQueue();

    expect(app.store.kept.keys, {_done});
  });

  Future<Object?> shown(_App app) async {
    await app.container.read(playerControllerProvider.notifier).playAll([
      trackOf(getLucky.id.value),
    ], 0);
    final subscription = app.container.listen(
      currentLyricsProvider('fr'),
      (_, _) {},
    );
    addTearDown(subscription.close);
    final read = await app.container.read(currentLyricsProvider('fr').future);
    return read?.fold<Object>((lyrics) => lyrics, (failure) => failure);
  }

  test('should show the kept lyrics without the server', () async {
    final app = _App()
      ..store.kept[_done] = sampleLyrics
      ..source.outcome = const Err(LyricsFailure.offline);

    expect(await shown(app), sampleLyrics);
    expect(app.source.asked, isEmpty);
  });

  test('should ask the server when nothing can be read here', () async {
    final app = _App()..store.failing = true;

    expect(await shown(app), sampleLyrics);
    expect(app.source.asked, hasLength(1));
  });
}
