import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_palette.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/presentation/display_theme.dart';

Color _background(ThemeData theme) => theme.scaffoldBackgroundColor;

void main() {
  test('should follow the system brightness by default', () {
    final themes = DisplayTheme.of(ThemeChoice.system);

    expect(themes.mode, ThemeMode.system);
    expect(_background(themes.light), AppPalette.light.background);
    expect(_background(themes.dark), AppPalette.dark.background);
  });

  test('should follow the system high contrast by default', () {
    final themes = DisplayTheme.of(ThemeChoice.system);

    expect(
      _background(themes.highContrastDark),
      AppPalette.highContrastDark.background,
    );
  });

  test('should force the light theme', () {
    expect(DisplayTheme.of(ThemeChoice.light).mode, ThemeMode.light);
  });

  test('should force the dark theme', () {
    expect(DisplayTheme.of(ThemeChoice.dark).mode, ThemeMode.dark);
  });

  test('should use high contrast in light and dark when chosen', () {
    final themes = DisplayTheme.of(ThemeChoice.highContrast);

    expect(themes.mode, ThemeMode.system);
    expect(_background(themes.dark), AppPalette.highContrastDark.background);
    expect(
      themes.light.colorScheme.primary,
      AppPalette.highContrastLight.primary,
    );
  });
}
