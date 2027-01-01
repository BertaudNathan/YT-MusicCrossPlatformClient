import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/library/domain/saved_items.dart';
import 'package:ytmusic_client/features/library/infrastructure/memory_saved_items.dart';
import 'package:ytmusic_client/features/library/presentation/saved_items_providers.dart';
import 'package:ytmusic_client/features/player/application/playback_state.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_providers.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_routes.dart';
import 'package:ytmusic_client/features/search/presentation/radio_launcher.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../downloads/presentation/download_doubles.dart';
import '../../player/presentation/player_harness.dart';
import '../application/catalog_page_fakes.dart';
import '../application/radio_fakes.dart';

/// Pages album et artiste, routées comme dans l'app, branchées sur des
/// doubles.
final class CatalogPageHarness {
  final pages = FakeCatalogPages();
  final radios = FakeRadios();
  final player = PlayerDoubles();

  /// Albums et artistes enregistrés dans la bibliothèque.
  final saved = MemorySavedItems();

  /// Liens externes ouverts.
  final links = <Uri>[];
  late final GoRouter router;

  Future<void> pump(
    WidgetTester tester,
    String location, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
    bool settle = true,
    bool spaceOpen = true,
    DownloadDoubles? downloads,
  }) async {
    router = GoRouter(initialLocation: location, routes: catalogPageRoutes);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogPagesProvider.overrideWithValue(pages),
          radiosProvider.overrideWithValue(radios),
          savedItemsStoreProvider.overrideWithValue(saved),
          savedItemsWritableProvider.overrideWithValue(spaceOpen),
          urlOpenerProvider.overrideWithValue((uri) async {
            links.add(uri);
            return true;
          }),
          ...?downloads?.overrides,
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
    await downloads?.start(tester);
  }

  /// Albums et artistes enregistrés, du dernier au premier.
  Future<List<SavedItem>> savedItems(WidgetTester tester) async =>
      await tester.runAsync(() => saved.watch().first) ?? const [];

  /// Chemin affiché.
  String get path =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;

  /// État du lecteur.
  PlaybackState playerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
          .read(playerControllerProvider);
}
