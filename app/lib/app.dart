import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_router.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/settings/presentation/system_locale_resolver.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Racine de l'application : thème, langue et navigation.
class YtMusicApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Garde ouvert l'espace du compte connecté et le verrouille à la
    // déconnexion (US-AUTH-07), sans reconstruire l'app.
    ref.listen(openSpaceProvider, (_, _) {});
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveSystemLocale,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
