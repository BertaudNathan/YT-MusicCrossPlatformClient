import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/app.dart';
import 'package:ytmusic_client/core/routing/app_router.dart';
import 'package:ytmusic_client/core/routing/app_routes.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/sign_in_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';

import '../../features/auth/application/auth_fakes.dart';
import '../../features/auth/application/space_fakes.dart';

final _account = Account(
  id: AccountId.create('abc').fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create('Léa')
      .fold((n) => n, (f) => throw StateError(f.code)),
);

final class _InitialAuthController extends AuthController {
  new(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

/// Écran de code figé sur le chargement : le routeur seul est testé ici.
final class _LoadingSignInController extends SignInController {
  @override
  SignInState build() => const SignInLoading();
}

Future<ProviderContainer> _pumpApp(
  WidgetTester tester,
  AuthState initial,
) async {
  tester.platformDispatcher.localesTestValue = const [Locale('en')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final container = ProviderContainer(
    overrides: [
      authStateProvider.overrideWith(() => _InitialAuthController(initial)),
      // Aucun stockage ni réseau réels dans les tests du routeur.
      sessionStoreProvider.overrideWithValue(FakeSessionStore()),
      tokenRevokerProvider.overrideWithValue(FakeTokenRevoker()),
      accountSpacesProvider.overrideWithValue(FakeAccountSpaces()),
      spaceFilesProvider.overrideWithValue(FakeSpaceFiles()),
      spaceDatabaseOpenerProvider.overrideWithValue(const NoSpaceDatabase()),
      signInControllerProvider.overrideWith(_LoadingSignInController.new),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const YtMusicApp()),
  );
  await tester.pump();
  return container;
}

Future<void> _openDeepLink(
  WidgetTester tester,
  ProviderContainer container,
  String location,
) async {
  container.read(appRouterProvider).go(location);
  await tester.pump();
  await tester.pump();
}

String _currentPath(ProviderContainer container) => container
    .read(appRouterProvider)
    .routerDelegate
    .currentConfiguration
    .uri
    .path;

/// Route affichée au sommet de la pile, y compris après un `push`.
String _visiblePath(ProviderContainer container) => container
    .read(appRouterProvider)
    .routerDelegate
    .currentConfiguration
    .last
    .matchedLocation;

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
      final container = await _pumpApp(tester, const Unauthenticated());

      await _openDeepLink(tester, container, AppRoutes.home);

      expect(_currentPath(container), AppRoutes.welcome);
      expect(find.text('Sign in with YouTube Music'), findsOneWidget);
    });

    testWidgets('should open the requested route once signed in', (
      tester,
    ) async {
      final container = await _pumpApp(tester, const Unauthenticated());
      await _openDeepLink(tester, container, AppRoutes.home);

      container.read(authStateProvider.notifier).signedIn(_account);
      await tester.pump();
      await tester.pump();

      expect(_currentPath(container), AppRoutes.home);
    });

    testWidgets('should return to sign-in when the account signs out', (
      tester,
    ) async {
      final container = await _pumpApp(tester, Authenticated(_account));
      await _openDeepLink(tester, container, AppRoutes.home);

      await tester.tap(find.byTooltip('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();

      expect(_currentPath(container), AppRoutes.welcome);
      expect(container.read(authStateProvider), const Unauthenticated());
    });

    testWidgets('should ask to sign in again when the session expires', (
      tester,
    ) async {
      final container = await _pumpApp(tester, Authenticated(_account));
      await _openDeepLink(tester, container, AppRoutes.home);

      container.read(authStateProvider.notifier).sessionExpired(_account);
      await tester.pump();
      await tester.pump();

      expect(_currentPath(container), AppRoutes.welcome);
      expect(find.textContaining('Your session has expired'), findsOneWidget);
      expect(find.textContaining('Léa'), findsOneWidget);
    });

    testWidgets('should not mention an expiry on a first sign-in', (
      tester,
    ) async {
      await _pumpApp(tester, const Unauthenticated());

      expect(find.textContaining('Your session has expired'), findsNothing);
    });

    testWidgets('should open a legal page from the welcome screen', (
      tester,
    ) async {
      final container = await _pumpApp(tester, const Unauthenticated());

      await tester.ensureVisible(find.text('Privacy policy'));
      await tester.tap(find.text('Privacy policy'));
      await tester.pumpAndSettle();

      expect(_visiblePath(container), AppRoutes.privacyPolicy);
      expect(find.text('Who is responsible'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(_currentPath(container), AppRoutes.welcome);
    });

    for (final (link, path) in [
      ('Legal notice', AppRoutes.legalNotice),
      ('Accessibility statement', AppRoutes.accessibilityStatement),
    ]) {
      testWidgets('should link the welcome screen to the $link', (
        tester,
      ) async {
        final container = await _pumpApp(tester, const Unauthenticated());

        await tester.ensureVisible(find.text(link));
        await tester.tap(find.text(link));
        await tester.pumpAndSettle();

        expect(_visiblePath(container), path);
      });
    }

    testWidgets('should return to welcome from a legal page opened directly', (
      tester,
    ) async {
      final container = await _pumpApp(tester, const Unauthenticated());
      await _openDeepLink(tester, container, AppRoutes.legalNotice);

      expect(find.text('Publisher'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(_currentPath(container), AppRoutes.welcome);
    });

    testWidgets('should keep a legal page open while signed in', (
      tester,
    ) async {
      final container = await _pumpApp(tester, Authenticated(_account));
      await _openDeepLink(tester, container, AppRoutes.accessibilityStatement);

      expect(_currentPath(container), AppRoutes.accessibilityStatement);
    });

    testWidgets('should open the code page from the welcome button', (
      tester,
    ) async {
      final container = await _pumpApp(tester, const Unauthenticated());
      await _openDeepLink(tester, container, AppRoutes.home);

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
      final container = await _pumpApp(tester, const Unknown());

      expect(_currentPath(container), AppRoutes.starting);
      expect(find.bySemanticsLabel('Restoring your session'), findsOneWidget);
    });
  });

  group('Protected pages accessibility', () {
    testWidgets('should meet accessibility guidelines on the home page', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final container = await _pumpApp(tester, Authenticated(_account));
      await _openDeepLink(tester, container, AppRoutes.home);

      expect(find.text('Home'), findsOneWidget);
      await _expectAccessible(tester);
      handle.dispose();
    });

    testWidgets('should meet accessibility guidelines after an expiry', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, SessionExpired(_account));

      await _expectAccessible(tester);
      handle.dispose();
    });

    testWidgets('should meet accessibility guidelines on the welcome page', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, const Unauthenticated());

      await _expectAccessible(tester);
      handle.dispose();
    });

    testWidgets('should meet accessibility guidelines on the starting page', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, const Unknown());

      await _expectAccessible(tester);
      handle.dispose();
    });
  });
}
