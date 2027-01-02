import 'package:shared_preferences/shared_preferences.dart';
import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/download_quota.dart';
import 'package:ytmusic_client/core/domain/download_settings.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/domain/settings_store.dart';

const _language = 'display.language';
const _theme = 'display.theme';
const _reduceMotion = 'display.reduceMotion';
const _unmeteredQuality = 'playback.quality.unmetered';
const _mobileQuality = 'playback.quality.mobile';
const _downloadOnWifiOnly = 'downloads.wifiOnly';
const _downloadQuality = 'downloads.quality';
const _downloadQuota = 'downloads.quota';
const _downloadLyrics = 'downloads.lyrics';
const _continueWithRadio = 'playback.continueWithRadio';
const _lyricsFollow = 'lyrics.follow';

/// Réglages de l'appareil dans les préférences de la plateforme (ADR 0014,
/// 0016, 0029) :
/// ni secret ni donnée de compte, seulement des choix d'affichage. Chaque
/// valeur relue est validée ; une valeur illisible redevient celle par défaut.
final class PreferencesSettingsStore implements SettingsStore {
  const new(this._preferences);

  final SharedPreferencesAsync _preferences;

  @override
  Future<DisplaySettings> load() async => DisplaySettings(
    language: _localeOf(await _read(_preferences.getString, _language)),
    theme:
        ThemeChoice.parse(await _read(_preferences.getString, _theme) ?? '') ??
        ThemeChoice.system,
    reduceMotion: await _read(_preferences.getBool, _reduceMotion) ?? false,
  );

  @override
  Future<Result<void, SettingsNotSavedFailure>> save(
    DisplaySettings settings,
  ) async {
    try {
      final language = settings.language;
      await (language == null
          ? _preferences.remove(_language)
          : _preferences.setString(_language, language.toString()));
      await _preferences.setString(_theme, settings.theme.name);
      await _preferences.setBool(_reduceMotion, settings.reduceMotion);
      return const Success(null);
    } on Exception {
      return const Err(SettingsNotSavedFailure());
    }
  }

  @override
  Future<AudioQualityChoices> loadAudioQuality() async {
    const defaults = AudioQualityChoices();
    return AudioQualityChoices(
      unmetered: await _quality(_unmeteredQuality) ?? defaults.unmetered,
      mobile: await _quality(_mobileQuality) ?? defaults.mobile,
    );
  }

  @override
  Future<Result<void, SettingsNotSavedFailure>> saveAudioQuality(
    AudioQualityChoices choices,
  ) async {
    try {
      await _preferences.setString(_unmeteredQuality, choices.unmetered.name);
      await _preferences.setString(_mobileQuality, choices.mobile.name);
      return const Success(null);
    } on Exception {
      return const Err(SettingsNotSavedFailure());
    }
  }

  @override
  Future<DownloadSettings> loadDownloadSettings() async {
    const defaults = DownloadSettings();
    return DownloadSettings(
      wifiOnly:
          await _read(_preferences.getBool, _downloadOnWifiOnly) ??
          defaults.wifiOnly,
      quality: await _quality(_downloadQuality) ?? defaults.quality,
      quota:
          DownloadQuota.parse(
            await _read(_preferences.getString, _downloadQuota) ?? '',
          ) ??
          defaults.quota,
      lyrics:
          await _read(_preferences.getBool, _downloadLyrics) ?? defaults.lyrics,
    );
  }

  @override
  Future<Result<void, SettingsNotSavedFailure>> saveDownloadSettings(
    DownloadSettings settings,
  ) async {
    try {
      await _preferences.setBool(_downloadOnWifiOnly, settings.wifiOnly);
      await _preferences.setString(_downloadQuality, settings.quality.name);
      await _preferences.setString(_downloadQuota, settings.quota.name);
      await _preferences.setBool(_downloadLyrics, settings.lyrics);
      return const Success(null);
    } on Exception {
      return const Err(SettingsNotSavedFailure());
    }
  }

  @override
  Future<bool> loadContinueWithRadio() async =>
      await _read(_preferences.getBool, _continueWithRadio) ?? true;

  @override
  Future<Result<void, SettingsNotSavedFailure>> saveContinueWithRadio({
    required bool on,
  }) => _saveSwitch(_continueWithRadio, on: on);

  @override
  Future<bool> loadLyricsFollow() async =>
      await _read(_preferences.getBool, _lyricsFollow) ?? true;

  @override
  Future<Result<void, SettingsNotSavedFailure>> saveLyricsFollow({
    required bool on,
  }) => _saveSwitch(_lyricsFollow, on: on);

  Future<Result<void, SettingsNotSavedFailure>> _saveSwitch(
    String name, {
    required bool on,
  }) async {
    try {
      await _preferences.setBool(name, on);
      return const Success(null);
    } on Exception {
      return const Err(SettingsNotSavedFailure());
    }
  }

  Future<AudioQuality?> _quality(String key) async =>
      AudioQuality.parse(await _read(_preferences.getString, key) ?? '');

  /// Valeur de [key], ou `null` si elle manque ou n'a pas le bon type.
  static Future<T?> _read<T>(
    Future<T?> Function(String key) read,
    String key,
  ) async {
    try {
      return await read(key);
      // Une valeur d'un autre type lève une TypeError, pas une Exception.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return null;
    }
  }

  static AppLocale? _localeOf(String? raw) {
    if (raw == null) return null;
    final [language, ...country] = raw.split('_');
    if (country.length > 1) return null;
    return AppLocale.create(
      language,
      country.firstOrNull,
    ).fold((locale) => locale, (_) => null);
  }
}
