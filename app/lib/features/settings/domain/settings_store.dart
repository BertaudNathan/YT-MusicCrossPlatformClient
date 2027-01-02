import 'package:ytmusic_client/core/domain/audio_quality.dart';
import 'package:ytmusic_client/core/domain/download_settings.dart';
import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';

/// Les réglages n'ont pas pu être enregistrés : ils valent jusqu'à la
/// fermeture de l'app.
final class SettingsNotSavedFailure extends Failure {
  const new() : super('settings_not_saved');
}

/// Réglages de l'appareil, hors des espaces de compte : affichage (ADR 0014),
/// qualité audio (ADR 0016) et téléchargements (ADR 0029).
abstract interface class SettingsStore {
  /// Réglages enregistrés ; ceux par défaut pour ce qui est illisible.
  Future<DisplaySettings> load();

  Future<Result<void, SettingsNotSavedFailure>> save(DisplaySettings settings);

  /// Qualités enregistrées ; celle par défaut pour un choix illisible.
  Future<AudioQualityChoices> loadAudioQuality();

  Future<Result<void, SettingsNotSavedFailure>> saveAudioQuality(
    AudioQualityChoices choices,
  );

  /// Choix de téléchargement ; ceux par défaut pour ce qui est illisible.
  Future<DownloadSettings> loadDownloadSettings();

  Future<Result<void, SettingsNotSavedFailure>> saveDownloadSettings(
    DownloadSettings settings,
  );

  /// Continuer avec une radio en fin de file (US-QUEUE-05) ; oui par défaut.
  Future<bool> loadContinueWithRadio();

  Future<Result<void, SettingsNotSavedFailure>> saveContinueWithRadio({
    required bool on,
  });

  /// Les paroles minutées défilent avec la musique (US-LYRICS-02) ; oui par
  /// défaut.
  Future<bool> loadLyricsFollow();

  Future<Result<void, SettingsNotSavedFailure>> saveLyricsFollow({
    required bool on,
  });
}
