import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/core/ui/components/side_navigation.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';

import '../../features/library/application/library_fakes.dart';
import '../../features/library/library_samples.dart';
import '../ui/components/component_harness.dart';
import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

Future<ProviderContainer> _open(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  String path = AppRoutes.home,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = await pumpApp(
    tester,
    Authenticated(_account),
    overrides: [
      libraryRepositoryProvider.overrideWithValue(
        FakeLibraryRepository(kept: sampleLibrary),
      ),
      playlistRepositoryProvider.overrideWithValue(
        FakePlaylistRepository(kept: [samplePlaylist]),
      ),
    ],
  );
  await openDeepLink(tester, container, path);
  await tester.pumpAndSettle();
  return container;
}

Finder _entry(String label) => find.descendant(
  of: find.byType(SideNavigation),
  matching: find.widgetWithText(SideNavigationTile, label),
);

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(_entry(label));
  await tester.pumpAndSettle();
}

bool _selected(WidgetTester tester, String label) =>
    tester.widget<SideNavigationTile>(_entry(label)).selected;

void main() {
  testWidgets('should list the pages and playlists on a wide screen', (
    tester,
  ) async {
    await _open(tester);

    for (final label in ['Home', 'Search', 'Library', 'Settings']) {
      expect(_entry(label), findsOneWidget, reason: label);
    }
    expect(_entry('Liked songs'), findsOneWidget);
    expect(_entry(running.title), findsOneWidget);
    expect(find.text('Create a playlist'), findsOneWidget);
    expect(_selected(tester, 'Home'), isTrue);
    // L'accueil ne répète pas ce que la barre offre.
    expect(find.byTooltip('Library'), findsNothing);
  });

  for (final size in const [Size(400, 860), Size(800, 1200), Size(900, 400)]) {
    testWidgets('should stay out of the way at $size', (tester) async {
      await _open(tester, size: size);

      expect(find.byType(SideNavigation), findsNothing);
      expect(find.byTooltip('Library'), findsOneWidget);
    });
  }

  testWidgets('should open a page and show which one it is', (tester) async {
    final container = await _open(tester);

    await _tap(tester, running.title);

    expect(visiblePath(container), AppRoutes.playlistOf(running.id.value));
    expect(_selected(tester, running.title), isTrue);
    expect(_selected(tester, 'Home'), isFalse);
  });

  testWidgets('should replace the page instead of piling pages up', (
    tester,
  ) async {
    final container = await _open(tester);

    await _tap(tester, 'Library');
    await _tap(tester, running.title);
    await _tap(tester, 'Settings');
    expect(visiblePath(container), AppRoutes.settings);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(visiblePath(container), AppRoutes.home);
  });

  testWidgets('should go back home', (tester) async {
    final container = await _open(tester);
    await _tap(tester, 'Library');
    // « Créer une playlist » n'est pas répété à côté de la barre.
    expect(find.text('Create a playlist'), findsOneWidget);

    await _tap(tester, 'Home');

    expect(visiblePath(container), AppRoutes.home);
    expect(find.byTooltip('Back'), findsNothing);
  });

  testWidgets('should keep unsaved changes below the page it opens', (
    tester,
  ) async {
    final container = await _open(tester);
    await _tap(tester, running.title);
    await tester.tap(find.byTooltip('Edit tracks'));
    await tester.pumpAndSettle();

    await _tap(tester, 'Settings');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(visiblePath(container), AppRoutes.playlistOf(running.id.value));
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('should create a playlist from any page', (tester) async {
    await _open(tester, path: AppRoutes.settings);

    await tester.tap(find.text('Create a playlist'));
    await tester.pumpAndSettle();

    expect(find.text('New playlist'), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets);
  });

  testWidgets('should meet accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester);

    await expectAccessibleComponent(tester);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });
}
