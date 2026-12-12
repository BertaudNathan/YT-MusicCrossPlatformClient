import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/player/application/playback_state.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_providers.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_routes.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../player/presentation/player_harness.dart';
import '../application/catalog_page_fakes.dart';

/// Pages album et artiste, routées comme dans l'app, branchées sur des
/// doubles.
final class CatalogPageHarness {
  final pages = FakeCatalogPages();
  final player = PlayerDoubles();

  /// Liens externes ouverts.
  final links = <Uri>[];
  late final GoRouter router;

  Future<void> pump(
    WidgetTester tester,
    String location, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
    bool settle = true,
  }) async {
    router = GoRouter(initialLocation: location, routes: catalogPageRoutes);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogPagesProvider.overrideWithValue(pages),
          urlOpenerProvider.overrideWithValue((uri) async {
            links.add(uri);
            return true;
          }),
          ...player.overrides,
        ],
        child: MaterialApp.router(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  /// Chemin affiché.
  String get path =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;

  /// État du lecteur.
  PlaybackState playerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
          .read(playerControllerProvider);
}
