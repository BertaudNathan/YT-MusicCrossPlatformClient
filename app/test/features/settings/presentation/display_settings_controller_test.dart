import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';

import '../settings_fakes.dart';

ProviderContainer _containerWith(
  FakeSettingsStore store, {
  DisplaySettings initial = const DisplaySettings(),
}) {
  final container = ProviderContainer(
    overrides: [
      settingsStoreProvider.overrideWithValue(store),
      initialDisplaySettingsProvider.overrideWithValue(initial),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('should start from the settings read at launch', () {
    const initial = DisplaySettings(theme: ThemeChoice.dark);
    final container = _containerWith(FakeSettingsStore(), initial: initial);

    expect(container.read(displaySettingsProvider), initial);
  });

  test('should apply and save a chosen language', () async {
    final store = FakeSettingsStore();
    final container = _containerWith(store);

    await container
        .read(displaySettingsProvider.notifier)
        .chooseLanguage(const AppLocale.of('fr'));

    expect(
      container.read(displaySettingsProvider).language,
      const AppLocale.of('fr'),
    );
    expect(store.saved.language, const AppLocale.of('fr'));
  });

  test('should apply and save a chosen theme', () async {
    final store = FakeSettingsStore();
    final container = _containerWith(store);

    await container
        .read(displaySettingsProvider.notifier)
        .chooseTheme(ThemeChoice.highContrast);

    expect(
      container.read(displaySettingsProvider).theme,
      ThemeChoice.highContrast,
    );
    expect(store.saved.theme, ThemeChoice.highContrast);
  });

  test('should apply and save reduced motion', () async {
    final store = FakeSettingsStore();
    final container = _containerWith(store);

    await container
        .read(displaySettingsProvider.notifier)
        .reduceMotion(reduce: true);

    expect(container.read(displaySettingsProvider).reduceMotion, isTrue);
    expect(store.saved.reduceMotion, isTrue);
  });

  test('should keep the choice for the session when saving fails', () async {
    final store = FakeSettingsStore()..failing = true;
    final container = _containerWith(store);

    await container
        .read(displaySettingsProvider.notifier)
        .chooseTheme(ThemeChoice.dark);

    expect(container.read(displaySettingsProvider).theme, ThemeChoice.dark);
  });
}
