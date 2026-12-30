import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_router.dart';
import 'package:ytmusic_client/core/routing/document_title.dart';
import 'package:ytmusic_client/core/ui/components/artwork_images.dart';
import 'package:ytmusic_client/core/ui/components/focus_ring.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/auth/presentation/artwork_cache_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_artwork.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_notice_providers.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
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
    _keepAppServices(ref);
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
      builder: (context, child) =>
          _AppFrame(reduceMotion: settings.reduceMotion, child: child),
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}

/// Garde ouverts les services de toute l'app, sans la reconstruire : l'espace
/// du compte connecté, verrouillé à la déconnexion (US-AUTH-07), le ménage
/// des pochettes et des téléchargements, et l'ouverture de leur page par la
/// notification.
void _keepAppServices(WidgetRef ref) => ref
  ..listen(openSpaceProvider, (_, _) {})
  ..listen(artworkCacheGuardProvider, (_, _) {})
  ..listen(downloadSweepProvider, (_, _) {})
  ..listen(downloadNoticeTapsProvider, (_, _) {});

/// Autour de chaque page : les pochettes de l'app, les animations réduites, le
/// titre de la page et le contour du focus.
class _AppFrame extends ConsumerWidget {
  const new({required this.reduceMotion, required this.child});

  final bool reduceMotion;
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ArtworkImages(
    imageOf: ref.watch(artworkImageOfProvider),
    child: ReducedMotion(
      chosen: reduceMotion,
      child: DocumentTitle(
        router: ref.watch(appRouterProvider),
        child: FocusRing(child: child ?? const SizedBox.shrink()),
      ),
    ),
  );
}
