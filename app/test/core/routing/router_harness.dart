import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/app.dart';
import 'package:ytmusic_client/core/routing/app_router.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/sign_in_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';

import '../../features/auth/application/auth_fakes.dart';
import '../../features/auth/application/space_fakes.dart';
import '../../features/player/player_fakes.dart';
import '../../features/settings/settings_fakes.dart';

// Application complète avec doubles, pour les tests du routeur.

final class InitialAuthController extends AuthController {
  new(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

/// Écran de code figé sur le chargement : le routeur seul est testé ici.
final class LoadingSignInController extends SignInController {
  @override
  SignInState build() => const SignInLoading();
}

Future<ProviderContainer> pumpApp(
  WidgetTester tester,
  AuthState initial, {
  FakeEngine? engine,
  FakeSettingsStore? settings,
  List<Override> overrides = const [],
}) async {
  tester.platformDispatcher.localesTestValue = const [Locale('en')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final container = ProviderContainer(
    overrides: [
      authStateProvider.overrideWith(() => InitialAuthController(initial)),
      // Aucun stockage ni réseau réels dans les tests du routeur.
      sessionStoreProvider.overrideWithValue(FakeSessionStore()),
      tokenRevokerProvider.overrideWithValue(FakeTokenRevoker()),
      accountSpacesProvider.overrideWithValue(FakeAccountSpaces()),
      spaceFilesProvider.overrideWithValue(FakeSpaceFiles()),
      spaceDatabaseOpenerProvider.overrideWithValue(const NoSpaceDatabase()),
      signInControllerProvider.overrideWith(LoadingSignInController.new),
      // Ni YouTube ni moteur audio réels.
      playbackOpenerProvider.overrideWithValue(
        (_, _) => (resolver: FakeResolver(), engine: engine ?? FakeEngine()),
      ),
      // Réglages d'affichage en mémoire, sans préférences de la plateforme.
      settingsStoreProvider.overrideWithValue(settings ?? FakeSettingsStore()),
      // Ni réseau réel : le réseau reste inconnu, compté comme le Wi-Fi.
      networkKindProvider.overrideWith((ref) => const Stream.empty()),
      networkPresenceProvider.overrideWithValue(const Stream.empty()),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const YtMusicApp()),
  );
  await tester.pump();
  return container;
}

Future<void> openDeepLink(
  WidgetTester tester,
  ProviderContainer container,
  String location,
) async {
  container.read(appRouterProvider).go(location);
  await tester.pump();
  await tester.pump();
}

String currentPath(ProviderContainer container) => container
    .read(appRouterProvider)
    .routerDelegate
    .currentConfiguration
    .uri
    .path;

/// Route affichée au sommet de la pile, y compris après un `push`.
String visiblePath(ProviderContainer container) => container
    .read(appRouterProvider)
    .routerDelegate
    .currentConfiguration
    .last
    .matchedLocation;
