import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_router.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/display_theme.dart';
import 'package:ytmusic_client/features/settings/presentation/reduced_motion.dart';
import 'package:ytmusic_client/features/settings/presentation/system_locale_resolver.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Racine de l'application : thème, langue et navigation, selon les réglages
/// d'affichage de l'appareil (US-SETTINGS-01 à 03).
class YtMusicApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Garde ouvert l'espace du compte connecté et le verrouille à la
    // déconnexion (US-AUTH-07), sans reconstruire l'app.
    ref.listen(openSpaceProvider, (_, _) {});
    final settings = ref.watch(displaySettingsProvider);
    final language = settings.language;
    final themes = DisplayTheme.of(settings.theme);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      themeMode: themes.mode,
      theme: themes.light,
      darkTheme: themes.dark,
      highContrastTheme: themes.highContrastLight,
      highContrastDarkTheme: themes.highContrastDark,
      // Sans langue choisie, celle du système (résolue ci-dessous).
      locale: language == null
          ? null
          : Locale(language.languageCode, language.countryCode),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveSystemLocale,
      builder: (context, child) => ReducedMotion(
        chosen: settings.reduceMotion,
        child: child ?? const SizedBox.shrink(),
      ),
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
