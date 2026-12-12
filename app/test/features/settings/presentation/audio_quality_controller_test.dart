import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';

import '../settings_fakes.dart';

const _chosen = AudioQualityChoices(
  unmetered: AudioQuality.normal,
  mobile: AudioQuality.low,
);

ProviderContainer _containerWith(
  FakeSettingsStore store, {
  Stream<NetworkKind>? network,
}) {
  final container = ProviderContainer(
    overrides: [
      settingsStoreProvider.overrideWithValue(store),
      initialAudioQualityProvider.overrideWithValue(_chosen),
      networkKindProvider.overrideWith(
        (ref) => network ?? const Stream.empty(),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('audioQualityChoicesProvider', () {
    test('should start from the choices read at launch', () {
      final container = _containerWith(FakeSettingsStore());

      expect(container.read(audioQualityChoicesProvider), _chosen);
    });

    test('should apply and save the Wi-Fi quality', () async {
      final store = FakeSettingsStore();
      final container = _containerWith(store);

      await container
          .read(audioQualityChoicesProvider.notifier)
          .chooseUnmetered(AudioQuality.high);

      const expected = AudioQualityChoices(mobile: AudioQuality.low);
      expect(container.read(audioQualityChoicesProvider), expected);
      expect(store.savedAudioQuality, expected);
    });

    test('should apply and save the mobile data quality', () async {
      final store = FakeSettingsStore();
      final container = _containerWith(store);

      await container
          .read(audioQualityChoicesProvider.notifier)
          .chooseMobile(AudioQuality.normal);

      expect(
        container.read(audioQualityChoicesProvider).mobile,
        AudioQuality.normal,
      );
      expect(store.savedAudioQuality.mobile, AudioQuality.normal);
    });

    test('should keep a choice that could not be saved', () async {
      final store = FakeSettingsStore()..failing = true;
      final container = _containerWith(store);

      await container
          .read(audioQualityChoicesProvider.notifier)
          .chooseMobile(AudioQuality.high);

      expect(
        container.read(audioQualityChoicesProvider).mobile,
        AudioQuality.high,
      );
    });
  });

  group('currentAudioQualityProvider', () {
    test('should follow the network', () async {
      final network = StreamController<NetworkKind>();
      addTearDown(network.close);
      final container = _containerWith(
        FakeSettingsStore(),
        network: network.stream,
      )..listen(currentAudioQualityProvider, (_, _) {});

      network.add(NetworkKind.mobile);
      await pumpEventQueue();
      expect(container.read(currentAudioQualityProvider), AudioQuality.low);

      network.add(NetworkKind.unmetered);
      await pumpEventQueue();
      expect(container.read(currentAudioQualityProvider), AudioQuality.normal);
    });

    test('should count an unknown network as unmetered', () {
      final container = _containerWith(FakeSettingsStore());

      expect(container.read(currentAudioQualityProvider), AudioQuality.normal);
    });
  });
}
