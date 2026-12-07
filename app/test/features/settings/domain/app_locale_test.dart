import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';

void main() {
  group('AppLocale value semantics', () {
    test('should share the same hash code when locales are equal', () {
      expect(
        const AppLocale.of('fr', 'CA').hashCode,
        AppLocale.create('fr', 'CA').fold((l) => l.hashCode, (_) => 0),
      );
    });

    test('should render language and country separated by underscore', () {
      expect(const AppLocale.of('fr', 'CA').toString(), 'fr_CA');
    });

    test('should render only the language when country is absent', () {
      expect(const AppLocale.of('en').toString(), 'en');
    });
  });

  group('AppLocale.create', () {
    test('should normalise case when codes are valid', () {
      final result = AppLocale.create('FR', 'ca');

      expect(result, isA<Success<AppLocale, InvalidLocaleFailure>>());
      final locale = (result as Success<AppLocale, InvalidLocaleFailure>).value;
      expect(locale, const AppLocale.of('fr', 'CA'));
    });

    test('should accept a language without country', () {
      final result = AppLocale.create('en', null);

      expect(result, isA<Success<AppLocale, InvalidLocaleFailure>>());
    });

    for (final (language, country) in [
      ('', null),
      ('f', null),
      ('fren', null),
      ('f1', null),
      ('fr', 'C'),
      ('fr', 'CAN'),
    ]) {
      test('should fail when codes are "$language"/"$country"', () {
        final result = AppLocale.create(language, country);

        expect(result, isA<Err<AppLocale, InvalidLocaleFailure>>());
      });
    }
  });
}
