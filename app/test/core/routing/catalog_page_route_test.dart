import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_router.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/mini_player.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_kept_search_results.dart';
import 'package:ytmusic_client/features/search/infrastructure/memory_recent_searches.dart';
import 'package:ytmusic_client/features/search/presentation/catalog_page_providers.dart';
import 'package:ytmusic_client/features/search/presentation/search_providers.dart';

import '../../features/search/application/catalog_page_fakes.dart';
import '../../features/search/application/search_fakes.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

const _album = '/albums/MPREb_K8qWMWVqXGi';

void main() {
  group('Album and artist routes', () {
    for (final path in [_album, '/artists/UCRr1xG_2WIDs18a6cIiCxeA']) {
      testWidgets('should keep $path for signed-in accounts', (tester) async {
        final container = await pumpApp(tester, const Unauthenticated());

        await openDeepLink(tester, container, path);

        final shown = container
            .read(appRouterProvider)
            .routerDelegate
            .currentConfiguration
            .uri;
        expect(shown.path, AppRoutes.welcome);
        expect(shown.queryParameters['from'], path);
      });
    }

    testWidgets('should open an album, then its artist, from the search', (
      tester,
    ) async {
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          catalogSearchProvider.overrideWithValue(FakeCatalogSearch()),
          recentSearchesProvider.overrideWithValue(MemoryRecentSearches()),
          keptSearchResultsProvider.overrideWithValue(
            MemoryKeptSearchResults(),
          ),
          catalogPagesProvider.overrideWithValue(FakeCatalogPages()),
        ],
      );
      await openDeepLink(tester, container, AppRoutes.search);
      await tester.enterText(find.byType(TextField), 'daft punk');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Random Access Memories'));
      await tester.pumpAndSettle();
      expect(visiblePath(container), _album);
      expect(find.text('Get Lucky'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel("Open Daft Punk's page"));
      await tester.pumpAndSettle();
      expect(visiblePath(container), '/artists/UCRr1xG_2WIDs18a6cIiCxeA');
    });

    testWidgets('should open the artist of the playing track from the player', (
      tester,
    ) async {
      final container = await pumpApp(
        tester,
        Authenticated(_account),
        overrides: [
          catalogSearchProvider.overrideWithValue(FakeCatalogSearch()),
          recentSearchesProvider.overrideWithValue(MemoryRecentSearches()),
          keptSearchResultsProvider.overrideWithValue(
            MemoryKeptSearchResults(),
          ),
          catalogPagesProvider.overrideWithValue(FakeCatalogPages()),
        ],
      );
      await openDeepLink(tester, container, AppRoutes.search);
      await tester.enterText(find.byType(TextField), 'daft punk');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Instant Crush'));
      await tester.pumpAndSettle();

      await tester.tapOnText(
        find.textRange.ofSubstring(
          'Daft Punk',
          descendentOf: find.byType(MiniPlayer),
        ),
      );
      await tester.pumpAndSettle();

      expect(visiblePath(container), '/artists/UCRr1xG_2WIDs18a6cIiCxeA');
    });
  });
}
