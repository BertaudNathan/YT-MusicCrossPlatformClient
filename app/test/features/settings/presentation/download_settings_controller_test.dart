import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/download_quota.dart';
import 'package:ytmusic_client/core/domain/download_settings.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';

import '../settings_fakes.dart';

const _chosen = DownloadSettings(wifiOnly: false, quality: AudioQuality.low);

ProviderContainer _containerWith(FakeSettingsStore store) {
  final container = ProviderContainer(
    overrides: [
      settingsStoreProvider.overrideWithValue(store),
      initialDownloadSettingsProvider.overrideWithValue(_chosen),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('should start from the choices read at launch', () {
    final container = _containerWith(FakeSettingsStore());

    expect(container.read(downloadSettingsProvider), _chosen);
  });

  test('should apply and save each choice', () async {
    final store = FakeSettingsStore();
    final container = _containerWith(store);
    final controller = container.read(downloadSettingsProvider.notifier);

    await controller.chooseWifiOnly(only: true);
    await controller.chooseQuality(AudioQuality.high);
    await controller.chooseQuota(DownloadQuota.gb2);

    const expected = DownloadSettings(quota: DownloadQuota.gb2);
    expect(container.read(downloadSettingsProvider), expected);
    expect(store.savedDownloads, expected);
  });

  test('should keep a choice it cannot save until the app closes', () async {
    final store = FakeSettingsStore()..failing = true;
    final container = _containerWith(store);

    await container
        .read(downloadSettingsProvider.notifier)
        .chooseQuality(AudioQuality.normal);

    expect(
      container.read(downloadSettingsProvider).quality,
      AudioQuality.normal,
    );
    expect(store.savedDownloads, const DownloadSettings());
  });
}
