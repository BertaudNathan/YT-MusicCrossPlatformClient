import 'package:ytmusic_client/features/settings/domain/app_locale.dart';

/// Choisit la langue de l'app à partir des préférences du système, dans
/// l'ordre : langue + pays exacts, puis langue seule, puis préférence
/// suivante, puis [fallback] (voir docs/conventions/i18n.md).
final class ResolveLocale {
  const new({required this.supported, required this.fallback});

  /// Langues disponibles dans l'app.
  final List<AppLocale> supported;

  /// Langue utilisée si aucune préférence n'est disponible.
  final AppLocale fallback;

  AppLocale call(List<AppLocale> preferred) {
    for (final preference in preferred) {
      final match = _exactMatch(preference) ?? _languageMatch(preference);
      if (match != null) return match;
    }
    return fallback;
  }

  AppLocale? _exactMatch(AppLocale preference) {
    return supported.where((locale) => locale == preference).firstOrNull;
  }

  AppLocale? _languageMatch(AppLocale preference) {
    final sameLanguage = supported.where(
      (locale) => locale.languageCode == preference.languageCode,
    );
    return sameLanguage.where((l) => l.countryCode == null).firstOrNull ??
        sameLanguage.firstOrNull;
  }
}
