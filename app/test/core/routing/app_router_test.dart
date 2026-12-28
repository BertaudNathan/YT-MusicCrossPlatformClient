import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/routing/app_router.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/player/presentation/player_shell.dart';

import 'router_harness.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

Future<void> _expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  group('Authentication guard', () {
    // REC-AUTH-001 : aucun contenu sans compte, même par lien profond.
    testWidgets('should show sign-in when a deep link targets content', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.home);

      expect(currentPath(container), AppRoutes.welcome);
      expect(find.text('Sign in with YouTube Music'), findsOneWidget);
    });

    testWidgets('should keep the search for signed-in accounts', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await openDeepLink(tester, container, AppRoutes.search);

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should open the search from the home page', (tester) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);

      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.search);
      expect(find.text('Songs, albums, artists, playlists'), findsOneWidget);
    });

    testWidgets('should keep the player under the signed-in pages', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      expect(find.byType(PlayerShell), findsOneWidget);

      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();

      expect(find.byType(PlayerShell), findsOneWidget);
    });

    testWidgets('should open the requested route once signed in', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());
      await openDeepLink(tester, container, AppRoutes.home);

      container.read(authStateProvider.notifier).signedIn(_account);
      await tester.pump();
      await tester.pump();

      expect(currentPath(container), AppRoutes.home);
    });

    testWidgets('should return to sign-in when the account signs out', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);

      await tester.tap(find.byTooltip('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();

      expect(currentPath(container), AppRoutes.welcome);
      expect(container.read(authStateProvider), const Unauthenticated());
    });

    // REC-AUTH-010 : changer de compte mène droit au nouveau code.
    testWidgets('should show a new sign-in code when switching account', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);
      expect(find.text('Léa'), findsOneWidget);

      await tester.tap(find.byTooltip('Switch account'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Switch account'));
      // L'écran du code reste en chargement ici : pas de pumpAndSettle.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(currentPath(container), AppRoutes.signIn);
      expect(container.read(authStateProvider), const Unauthenticated());
    });

    testWidgets('should ask to sign in again when the session expires', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);

      container.read(authStateProvider.notifier).sessionExpired(_account);
      await tester.pump();
      await tester.pump();

      expect(currentPath(container), AppRoutes.welcome);
      expect(find.textContaining('Your session has expired'), findsOneWidget);
      expect(find.textContaining('Sign in again with Léa'), findsOneWidget);
    });

    testWidgets('should not mention an expiry on a first sign-in', (
      tester,
    ) async {
      await pumpApp(tester, const Unauthenticated());

      expect(find.textContaining('Your session has expired'), findsNothing);
    });

    testWidgets('should open a legal page from the welcome screen', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());

      await tester.ensureVisible(find.text('Privacy policy'));
      await tester.tap(find.text('Privacy policy'));
      await tester.pumpAndSettle();

      expect(visiblePath(container), AppRoutes.privacyPolicy);
      expect(find.text('Who is responsible'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(currentPath(container), AppRoutes.welcome);
    });

    for (final (link, path) in [
      ('Legal notice', AppRoutes.legalNotice),
      ('Accessibility statement', AppRoutes.accessibilityStatement),
    ]) {
      testWidgets('should link the welcome screen to the $link', (
        tester,
      ) async {
        final container = await pumpApp(tester, const Unauthenticated());

        await tester.ensureVisible(find.text(link));
        await tester.tap(find.text(link));
        await tester.pumpAndSettle();

        expect(visiblePath(container), path);
      });
    }

    testWidgets('should return to welcome from a legal page opened directly', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());
      await openDeepLink(tester, container, AppRoutes.legalNotice);

      expect(find.text('Publisher'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should keep a legal page open while signed in', (
      tester,
    ) async {
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.accessibilityStatement);

      expect(currentPath(container), AppRoutes.accessibilityStatement);
    });

    testWidgets('should open the code page from the welcome button', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unauthenticated());
      await openDeepLink(tester, container, AppRoutes.home);

      await tester.tap(find.text('Sign in with YouTube Music'));
      await tester.pump();
      await tester.pump();

      final uri = container
          .read(appRouterProvider)
          .routerDelegate
          .currentConfiguration
          .uri;
      expect(uri.toString(), '/sign-in?from=%2Fhome');
    });

    testWidgets('should show the starting page while restoring the session', (
      tester,
    ) async {
      final container = await pumpApp(tester, const Unknown());

      expect(currentPath(container), AppRoutes.starting);
      expect(find.bySemanticsLabel('Restoring your session'), findsOneWidget);
    });
  });

  group('Protected pages accessibility', () {
    testWidgets('should meet accessibility guidelines on the home page', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final container = await pumpApp(tester, Authenticated(_account));
      await openDeepLink(tester, container, AppRoutes.home);

      expect(find.text('Home'), findsOneWidget);
      await _expectAccessible(tester);
      handle.dispose();
    });

    testWidgets('should meet accessibility guidelines after an expiry', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, SessionExpired(_account));

      await _expectAccessible(tester);
      handle.dispose();
    });

    testWidgets('should meet accessibility guidelines on the welcome page', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, const Unauthenticated());

      await _expectAccessible(tester);
      handle.dispose();
    });

    testWidgets('should meet accessibility guidelines on the starting page', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, const Unknown());

      await _expectAccessible(tester);
      handle.dispose();
    });
  });
}
