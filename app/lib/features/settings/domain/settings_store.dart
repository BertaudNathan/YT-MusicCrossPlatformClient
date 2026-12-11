import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';

/// Les réglages n'ont pas pu être enregistrés : ils valent jusqu'à la
/// fermeture de l'app.
final class SettingsNotSavedFailure extends Failure {
  const new() : super('settings_not_saved');
}

/// Réglages d'affichage gardés sur l'appareil, hors des espaces de compte
/// (ADR 0014).
abstract interface class SettingsStore {
  /// Réglages enregistrés ; ceux par défaut pour ce qui est illisible.
  Future<DisplaySettings> load();

  Future<Result<void, SettingsNotSavedFailure>> save(DisplaySettings settings);
}
