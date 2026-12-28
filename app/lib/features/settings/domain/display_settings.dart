import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';

/// Thème choisi (US-SETTINGS-02).
enum ThemeChoice {
  /// Clair ou sombre comme le système, contraste élevé s'il le demande.
  system,
  light,
  dark,

  /// Contraste élevé, clair ou sombre comme le système.
  highContrast;

  /// Choix enregistré sous [name], ou `null` s'il est inconnu.
  static ThemeChoice? parse(String name) =>
      values.where((choice) => choice.name == name).firstOrNull;
}

/// Réglages d'affichage de l'appareil (US-SETTINGS-01 à 03) : ils valent
/// pour tous les comptes, dès l'écran de connexion.
@immutable
final class DisplaySettings {
  const new({
    this.language,
    this.theme = ThemeChoice.system,
    this.reduceMotion = false,
  });

  /// Langue choisie, ou `null` pour suivre le système.
  final AppLocale? language;

  final ThemeChoice theme;

  /// Animations réduites même si le système ne le demande pas.
  final bool reduceMotion;

  DisplaySettings withLanguage(AppLocale? language) => DisplaySettings(
    language: language,
    theme: theme,
    reduceMotion: reduceMotion,
  );

  DisplaySettings withTheme(ThemeChoice theme) => DisplaySettings(
    language: language,
    theme: theme,
    reduceMotion: reduceMotion,
  );

  DisplaySettings withReduceMotion({required bool reduce}) =>
      DisplaySettings(language: language, theme: theme, reduceMotion: reduce);

  @override
  bool operator ==(Object other) =>
      other is DisplaySettings &&
      other.language == language &&
      other.theme == theme &&
      other.reduceMotion == reduceMotion;

  @override
  int get hashCode => Object.hash(language, theme, reduceMotion);
}
