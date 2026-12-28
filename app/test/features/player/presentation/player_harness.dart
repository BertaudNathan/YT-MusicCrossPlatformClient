import 'package:flutter_riverpod/misc.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/account_id.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';

import '../../../core/routing/router_harness.dart';
import '../player_fakes.dart';

/// Lecture simulée pour les tests de l'interface : un compte connecté, un
/// moteur et un résolveur pilotés par le test.
final class PlayerDoubles {
  final engine = FakeEngine();
  final resolver = FakeResolver();
  final controls = FakeSystemControls();

  List<Override> get overrides => [
    authStateProvider.overrideWith(
      () => InitialAuthController(Authenticated(_account)),
    ),
    playbackOpenerProvider.overrideWithValue(
      (_, _) => (resolver: resolver, engine: engine),
    ),
    systemMediaControlsProvider.overrideWithValue(controls),
    // Ni réseau réel : l'accès au serveur reste inconnu, sans bandeau.
    networkPresenceProvider.overrideWithValue(const Stream.empty()),
  ];
}

final Account _account = _accountOf('abc', 'Léa');

/// Un autre compte, pour tester le changement de compte.
final Account otherAccount = _accountOf('def', 'Noé');

Account _accountOf(String id, String name) => Account(
  id: AccountId.create(id).fold((id) => id, (f) => throw StateError(f.code)),
  name: AccountName.create(name)
      .fold((n) => n, (f) => throw StateError(f.code)),
);
