import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/settings/presentation/continue_with_radio_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';

import '../settings_fakes.dart';

ProviderContainer _containerWith(FakeSettingsStore store, {bool on = true}) {
  final container = ProviderContainer(
    overrides: [
      settingsStoreProvider.overrideWithValue(store),
      initialContinueWithRadioProvider.overrideWithValue(on),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('should start from the choice read at launch', () {
    final container = _containerWith(FakeSettingsStore(), on: false);

    expect(container.read(continueWithRadioProvider), isFalse);
  });

  test('should keep a choice it cannot save until the app closes', () async {
    final store = FakeSettingsStore()..failing = true;
    final container = _containerWith(store);

    await container.read(continueWithRadioProvider.notifier).choose(on: false);

    expect(container.read(continueWithRadioProvider), isFalse);
    expect(store.savedContinueWithRadio, isTrue);
  });
}
