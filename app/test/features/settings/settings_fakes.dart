import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/download_settings.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/domain/settings_store.dart';

/// Réglages gardés en mémoire ; [failing] simule un enregistrement impossible.
final class FakeSettingsStore implements SettingsStore {
  new([this.saved = const DisplaySettings()]);

  DisplaySettings saved;
  AudioQualityChoices savedAudioQuality = const AudioQualityChoices();
  DownloadSettings savedDownloads = const DownloadSettings();
  bool savedContinueWithRadio = true;
  bool savedLyricsFollow = true;
  bool failing = false;

  @override
  Future<DisplaySettings> load() async => saved;

  @override
  Future<Result<void, SettingsNotSavedFailure>> save(
    DisplaySettings settings,
  ) async {
    if (failing) return const Err(SettingsNotSavedFailure());
    saved = settings;
    return const Success(null);
  }

  @override
  Future<AudioQualityChoices> loadAudioQuality() async => savedAudioQuality;

  @override
  Future<Result<void, SettingsNotSavedFailure>> saveAudioQuality(
    AudioQualityChoices choices,
  ) async {
    if (failing) return const Err(SettingsNotSavedFailure());
    savedAudioQuality = choices;
    return const Success(null);
  }

  @override
  Future<DownloadSettings> loadDownloadSettings() async => savedDownloads;

  @override
  Future<Result<void, SettingsNotSavedFailure>> saveDownloadSettings(
    DownloadSettings settings,
  ) async {
    if (failing) return const Err(SettingsNotSavedFailure());
    savedDownloads = settings;
    return const Success(null);
  }

  @override
  Future<bool> loadContinueWithRadio() async => savedContinueWithRadio;

  @override
  Future<Result<void, SettingsNotSavedFailure>> saveContinueWithRadio({
    required bool on,
  }) async {
    if (failing) return const Err(SettingsNotSavedFailure());
    savedContinueWithRadio = on;
    return const Success(null);
  }

  @override
  Future<bool> loadLyricsFollow() async => savedLyricsFollow;

  @override
  Future<Result<void, SettingsNotSavedFailure>> saveLyricsFollow({
    required bool on,
  }) async {
    if (failing) return const Err(SettingsNotSavedFailure());
    savedLyricsFollow = on;
    return const Success(null);
  }
}
