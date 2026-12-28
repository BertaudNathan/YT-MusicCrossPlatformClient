import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';

void main() {
  group('DisplaySettings', () {
    test('should follow the system by default', () {
      const settings = DisplaySettings();

      expect(settings.language, isNull);
      expect(settings.theme, ThemeChoice.system);
      expect(settings.reduceMotion, isFalse);
    });

    test('should change only the language', () {
      const settings = DisplaySettings(theme: ThemeChoice.dark);

      final changed = settings.withLanguage(const AppLocale.of('fr'));

      expect(changed.language, const AppLocale.of('fr'));
      expect(changed.theme, ThemeChoice.dark);
    });

    test('should go back to the system language', () {
      const settings = DisplaySettings(language: AppLocale.of('fr'));

      expect(settings.withLanguage(null).language, isNull);
    });

    test('should change only the theme', () {
      const settings = DisplaySettings(reduceMotion: true);

      final changed = settings.withTheme(ThemeChoice.highContrast);

      expect(changed.theme, ThemeChoice.highContrast);
      expect(changed.reduceMotion, isTrue);
    });

    test('should change only the motion preference', () {
      const settings = DisplaySettings(language: AppLocale.of('fr'));

      final changed = settings.withReduceMotion(reduce: true);

      expect(changed.reduceMotion, isTrue);
      expect(changed.language, const AppLocale.of('fr'));
    });

    test('should equal settings with the same choices', () {
      expect(
        const DisplaySettings(language: AppLocale.of('fr')),
        const DisplaySettings(language: AppLocale.of('fr')),
      );
      expect(
        const DisplaySettings(language: AppLocale.of('fr')).hashCode,
        const DisplaySettings(language: AppLocale.of('fr')).hashCode,
      );
    });
  });

  group('ThemeChoice.parse', () {
    for (final choice in ThemeChoice.values) {
      test('should read back ${choice.name}', () {
        expect(ThemeChoice.parse(choice.name), choice);
      });
    }

    test('should ignore an unknown value', () {
      expect(ThemeChoice.parse('purple'), isNull);
    });
  });
}
