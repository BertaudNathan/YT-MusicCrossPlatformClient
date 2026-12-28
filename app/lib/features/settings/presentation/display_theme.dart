import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';

/// Thèmes à donner à `MaterialApp` pour un [ThemeChoice] (US-SETTINGS-02).
/// Le contraste élevé demandé par le système l'emporte toujours.
final class DisplayTheme {
  const new _({required this.mode, required this.light, required this.dark});

  factory of(ThemeChoice choice) => switch (choice) {
    ThemeChoice.system => DisplayTheme._standard(ThemeMode.system),
    ThemeChoice.light => DisplayTheme._standard(ThemeMode.light),
    ThemeChoice.dark => DisplayTheme._standard(ThemeMode.dark),
    ThemeChoice.highContrast => DisplayTheme._(
      mode: ThemeMode.system,
      light: AppTheme.highContrastLight(),
      dark: AppTheme.highContrastDark(),
    ),
  };

  new _standard(ThemeMode mode)
    : this._(mode: mode, light: AppTheme.light(), dark: AppTheme.dark());

  final ThemeMode mode;
  final ThemeData light;
  final ThemeData dark;

  ThemeData get highContrastLight => AppTheme.highContrastLight();

  ThemeData get highContrastDark => AppTheme.highContrastDark();
}
