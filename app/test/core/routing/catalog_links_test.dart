import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/credit.dart';
import 'package:ytmusic_client/core/routing/catalog_links.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/theme/app_theme.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

import '../ui/components/component_harness.dart';

final _daft = Credit(
  'Daft Punk',
  pageId: 'UCRr1xG_2WIDs18a6cIiCxeA',
  artwork: ArtworkUrl.parse('https://lh3.googleusercontent.com/daft=w1080'),
);
const _pharrell = Credit(
  'Pharrell Williams',
  pageId: 'UCQrGy1Ho1XUYpWpNlOz2xXQ',
);
const _nile = Credit('Nile Rodgers');
const _ram = Credit('Random Access Memories', pageId: 'MPREb_K8qWMWVqXGi');

/// Un bouton par entrée de menu d'un titre crédité de [artists].
Future<GoRouter> _pump(WidgetTester tester, List<Credit> artists) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: Column(
            children: [
              for (final action in trackPageActions(
                context,
                artists: artists,
                album: _ram,
              ))
                TextButton(
                  onPressed: action.onSelected,
                  child: Text(action.label),
                ),
            ],
          ),
        ),
      ),
      GoRoute(
        path: '/artists/:id',
        builder: (_, state) => Text('artist ${state.pathParameters['id']}'),
      ),
      GoRoute(path: '/albums/:id', builder: (_, _) => const Text('album')),
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(
      theme: AppTheme.light(),
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  return router;
}

void main() {
  group('trackPageActions', () {
    testWidgets('should open the page of a single artist', (tester) async {
      await _pump(tester, [_daft, _nile]);

      expect(find.text('Go to artists'), findsNothing);
      await tester.tap(find.text('Go to artist'));
      await tester.pumpAndSettle();

      expect(find.text('artist UCRr1xG_2WIDs18a6cIiCxeA'), findsOneWidget);
    });

    testWidgets('should list several artists in a dialog, then open one', (
      tester,
    ) async {
      await _pump(tester, [_daft, _pharrell, _nile]);
      expect(find.text('Go to album'), findsOneWidget);

      await tester.tap(find.text('Go to artists'));
      await tester.pumpAndSettle();

      expect(find.text('Artists'), findsOneWidget);
      expect(find.text('Daft Punk'), findsOneWidget);
      expect(find.text('Pharrell Williams'), findsOneWidget);
      expect(find.text('Nile Rodgers'), findsNothing, reason: 'no page');
      final portraits = tester.widgetList<ArtworkImage>(
        find.byType(ArtworkImage),
      );
      expect(
        [for (final p in portraits) (p.uri, p.round)],
        [(_daft.artwork?.uri, true), (null, true)],
      );
      await expectAccessibleComponent(tester);

      await tester.tap(find.text('Pharrell Williams'));
      await tester.pumpAndSettle();

      expect(find.text('artist UCQrGy1Ho1XUYpWpNlOz2xXQ'), findsOneWidget);
    });

    testWidgets('should close the dialog without opening a page', (
      tester,
    ) async {
      await _pump(tester, [_daft, _pharrell]);
      await tester.tap(find.text('Go to artists'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      expect(find.text('Artists'), findsNothing);
      expect(find.text('Go to artists'), findsOneWidget);
    });

    testWidgets('should speak French', (tester) async {
      final router = await _pump(tester, [_daft, _pharrell]);
      expect(router, isNotNull);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light(),
          locale: const Locale('fr'),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.tap(find.text('Voir les artistes'));
      await tester.pumpAndSettle();

      expect(find.text('Artistes'), findsOneWidget);
      expect(find.text('Fermer'), findsOneWidget);
    });
  });
}
