import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/download_quota.dart';
import 'package:ytmusic_client/core/domain/download_settings.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/domain/settings_store.dart';
import 'package:ytmusic_client/features/settings/infrastructure/preferences_settings_store.dart';

PreferencesSettingsStore _storeWith([Map<String, Object> data = const {}]) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(data);
  return PreferencesSettingsStore(SharedPreferencesAsync());
}

void main() {
  test('should give the defaults when nothing is saved', () async {
    final store = _storeWith();

    expect(await store.load(), const DisplaySettings());
  });

  test('should read back saved settings', () async {
    final store = _storeWith();
    const settings = DisplaySettings(
      language: AppLocale.of('fr', 'CA'),
      theme: ThemeChoice.highContrast,
      reduceMotion: true,
    );

    final saved = await store.save(settings);

    expect(saved, isA<Success<void, SettingsNotSavedFailure>>());
    expect(await store.load(), settings);
  });

  test('should forget the language when the system one is chosen', () async {
    final store = _storeWith();
    await store.save(const DisplaySettings(language: AppLocale.of('fr')));

    await store.save(const DisplaySettings());

    expect((await store.load()).language, isNull);
  });

  test('should ignore invalid saved values', () async {
    final store = _storeWith({
      'display.language': 'not a locale',
      'display.theme': 'purple',
    });

    expect(await store.load(), const DisplaySettings());
  });

  test('should keep valid values next to invalid ones', () async {
    final store = _storeWith({
      'display.language': 'fr',
      'display.theme': 'purple',
      'display.reduceMotion': true,
    });

    expect(
      await store.load(),
      const DisplaySettings(language: AppLocale.of('fr'), reduceMotion: true),
    );
  });

  test('should give the defaults when values have the wrong type', () async {
    final store = _storeWith({'display.theme': 3});

    expect(await store.load(), const DisplaySettings());
  });

  group('audio quality', () {
    test('should give the defaults when nothing is saved', () async {
      expect(
        await _storeWith().loadAudioQuality(),
        const AudioQualityChoices(),
      );
    });

    test('should read back the saved choices', () async {
      final store = _storeWith();
      const choices = AudioQualityChoices(
        unmetered: AudioQuality.normal,
        mobile: AudioQuality.low,
      );

      final saved = await store.saveAudioQuality(choices);

      expect(saved, isA<Success<void, SettingsNotSavedFailure>>());
      expect(await store.loadAudioQuality(), choices);
    });

    test('should give the default for an unreadable choice', () async {
      final store = _storeWith({
        'playback.quality.unmetered': 'lossless',
        'playback.quality.mobile': 2,
      });

      expect(await store.loadAudioQuality(), const AudioQualityChoices());
    });
  });

  test('should keep playing with a radio unless told otherwise', () async {
    final store = _storeWith();
    expect(await store.loadContinueWithRadio(), isTrue);

    await store.saveContinueWithRadio(on: false);
    expect(await store.loadContinueWithRadio(), isFalse);

    final unreadable = _storeWith({'playback.continueWithRadio': 'no'});
    expect(await unreadable.loadContinueWithRadio(), isTrue);
  });

  test('should follow the lyrics unless told otherwise', () async {
    final store = _storeWith();
    expect(await store.loadLyricsFollow(), isTrue);

    await store.saveLyricsFollow(on: false);
    expect(await store.loadLyricsFollow(), isFalse);
  });

  group('downloads', () {
    test('should give the defaults when nothing is saved', () async {
      expect(
        await _storeWith().loadDownloadSettings(),
        const DownloadSettings(),
      );
    });

    test('should read back the saved choices', () async {
      final store = _storeWith();
      const settings = DownloadSettings(
        wifiOnly: false,
        quality: AudioQuality.normal,
        quota: DownloadQuota.gb5,
        lyrics: false,
      );

      final saved = await store.saveDownloadSettings(settings);

      expect(saved, isA<Success<void, SettingsNotSavedFailure>>());
      expect(await store.loadDownloadSettings(), settings);
    });

    test('should give the default for an unreadable choice', () async {
      final store = _storeWith({
        'downloads.wifiOnly': 'yes',
        'downloads.quality': 'lossless',
        'downloads.quota': 'gb3',
      });

      expect(await store.loadDownloadSettings(), const DownloadSettings());
    });
  });
}
