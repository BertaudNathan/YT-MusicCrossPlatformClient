import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/features/search/domain/search_result.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_kept_search_results.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';
import 'package:ytmusic_client/features/search/presentation/local_search_content.dart';
import 'package:ytmusic_client/features/search/presentation/search_page.dart';
import 'package:ytmusic_client/features/search/presentation/search_providers.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../../player/presentation/player_harness.dart';
import '../application/search_fakes.dart';

/// Page de recherche branchée sur des doubles.
final class SearchPageHarness {
  final catalog = FakeCatalogSearch();
  final recent = MemoryRecentSearches();
  final player = PlayerDoubles();

  /// Contenu gardé sur l'appareil, cherché hors connexion.
  List<SearchResult> local = const [];

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
    GoRouter? router,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogSearchProvider.overrideWithValue(catalog),
          recentSearchesProvider.overrideWithValue(recent),
          keptSearchResultsProvider.overrideWithValue(
            MemoryKeptSearchResults(),
          ),
          localSearchContentProvider.overrideWithValue(local),
          ...player.overrides,
        ],
        child: MaterialApp.router(
          theme: theme ?? AppTheme.light(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router ?? _searchOnly(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  static GoRouter _searchOnly() => GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const SearchPage())],
  );

  /// Conteneur des providers de la page affichée.
  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SearchPage)));
}

/// Saisit [text] et valide.
Future<void> searchFor(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

/// Le flux du stockage se lit hors de l'horloge simulée du test.
Future<List<String>?> recentOf(WidgetTester tester, SearchPageHarness page) =>
    tester.runAsync(() async {
      final recent = await page.recent.watch().first;
      return [for (final query in recent) query.text];
    });

/// Vérifie les règles d'accessibilité de la page affichée.
Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}
