import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_palette.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Thèmes clair et sombre construits uniquement à partir des tokens.
abstract final class AppTheme {
  static ThemeData light() => _build(AppPalette.light);

  static ThemeData dark() => _build(AppPalette.dark);

  /// Contraste élevé, clair.
  static ThemeData highContrastLight() => _build(AppPalette.highContrastLight);

  /// Contraste élevé, sombre.
  static ThemeData highContrastDark() => _build(AppPalette.highContrastDark);

  static ThemeData _build(AppPalette palette) {
    return ThemeData(
      colorScheme: _colorScheme(palette),
      scaffoldBackgroundColor: palette.background,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      sliderTheme: SliderThemeData(inactiveTrackColor: palette.track),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: _minButtonSize,
          padding: _buttonPadding,
        ),
      ),
    );
  }

  static const _minButtonSize = Size.square(AppSizes.minTapTarget);
  static const _buttonPadding = EdgeInsetsDirectional.symmetric(
    horizontal: AppSizes.spaceLg,
  );

  static ColorScheme _colorScheme(AppPalette palette) {
    return ColorScheme(
      brightness: palette.brightness,
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      secondary: palette.primary,
      onSecondary: palette.onPrimary,
      error: palette.error,
      onError: palette.onError,
      // Seul rôle libre pour un second rouge : les corbeilles.
      errorContainer: palette.danger,
      onErrorContainer: palette.onDanger,
      surface: palette.background,
      onSurface: palette.onBackground,
      surfaceContainer: palette.surface,
      onSurfaceVariant: palette.textSecondary,
    );
  }
}
