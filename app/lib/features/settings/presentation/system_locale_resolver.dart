import 'dart:ui';

import 'package:ytmusic_client/features/settings/domain/app_locale.dart';
import 'package:ytmusic_client/features/settings/domain/resolve_locale.dart';

const _english = AppLocale.of('en');

const _resolveLocale = ResolveLocale(
  supported: [_english, AppLocale.of('fr')],
  fallback: _english,
);

/// Adaptateur Flutter → domaine pour `localeListResolutionCallback` :
/// convertit les préférences système puis délègue à [ResolveLocale].
Locale resolveSystemLocale(List<Locale>? systemLocales, Iterable<Locale> _) {
  final preferred = (systemLocales ?? const <Locale>[])
      .map(_toAppLocale)
      .nonNulls
      .toList();
  final chosen = _resolveLocale(preferred);
  return Locale(chosen.languageCode, chosen.countryCode);
}

AppLocale? _toAppLocale(Locale locale) {
  return AppLocale.create(
    locale.languageCode,
    locale.countryCode,
  ).fold((appLocale) => appLocale, (_) => null);
}
