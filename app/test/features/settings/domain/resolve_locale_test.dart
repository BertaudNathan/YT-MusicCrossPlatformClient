import 'package:flutter_test/flutter_test.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';
import 'package:ytmusic_client/features/settings/domain/resolve_locale.dart';

const _en = AppLocale.of('en');
const _fr = AppLocale.of('fr');
const _frCa = AppLocale.of('fr', 'CA');
const _de = AppLocale.of('de');
const _es = AppLocale.of('es', 'ES');

void main() {
  const resolve = ResolveLocale(supported: [_en, _fr, _frCa], fallback: _en);

  group('ResolveLocale', () {
    test('should pick the exact language and country when supported', () {
      expect(resolve(const [_frCa]), _frCa);
    });

    test(
      'should fall back to the language alone when country is unsupported',
      () {
        expect(resolve(const [AppLocale.of('fr', 'BE')]), _fr);
      },
    );

    test(
      'should try the next system preference when the first is unsupported',
      () {
        expect(resolve(const [_de, _fr]), _fr);
      },
    );

    test('should return the fallback when no preference is supported', () {
      expect(resolve(const [_de, _es]), _en);
    });

    test('should return the fallback when the system gives no preference', () {
      expect(resolve(const []), _en);
    });

    test('should match a language-only preference to a regional variant', () {
      const regionalOnly = ResolveLocale(
        supported: [_frCa, _en],
        fallback: _en,
      );

      expect(regionalOnly(const [_fr]), _frCa);
    });
  });
}
