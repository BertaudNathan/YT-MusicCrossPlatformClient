import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/application/erase_account_space.dart';
import 'package:ytmusic_client/features/auth/application/restore_session.dart';
import 'package:ytmusic_client/features/auth/application/sign_out.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';

/// État de connexion courant, lu par la garde du routeur.
final authStateProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// Tient l'état de connexion de l'app. Au démarrage, l'état est `Unknown`
/// le temps de relire la session enregistrée, sans réseau (US-AUTH-03).
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    unawaited(_restore(RestoreSession(ref.read(sessionStoreProvider))));
    return const Unknown();
  }

  Future<void> _restore(RestoreSession restoreSession) async {
    final restored = await restoreSession();
    // Une connexion terminée entre-temps l'emporte sur la session relue.
    if (!ref.mounted || state is! Unknown) return;
    state = restored;
    if (restored is Authenticated) {
      // Détecte tôt un jeton révoqué ; hors-ligne, rien ne change.
      unawaited(ref.read(sessionProbeProvider).confirm());
    }
  }

  /// Un compte vient de se connecter.
  void signedIn(Account account) {
    ref.read(sessionKeeperProvider).forget();
    state = Authenticated(account);
  }

  /// Déconnecte le compte (US-AUTH-05) : session effacée de l'appareil,
  /// accès révoqué chez Google si le réseau le permet. Avec
  /// [eraseLocalData], l'espace local du compte est aussi effacé, sinon il
  /// est seulement verrouillé et retrouvé à la reconnexion.
  Future<void> signOut({bool eraseLocalData = false}) async {
    final account = _currentAccount;
    final keeper = ref.read(sessionKeeperProvider)..forget();
    // La base doit être fermée avant d'en supprimer le fichier.
    if (eraseLocalData) await _closeSpace();
    await SignOut(
      ref.read(sessionStoreProvider),
      ref.read(tokenRevokerProvider),
    )();
    // Un rafraîchissement lancé avant l'effacement ne doit pas rouvrir la
    // session : l'oublier à nouveau rend son résultat périmé.
    keeper.forget();
    if (eraseLocalData && account != null) {
      await EraseAccountSpace(
        ref.read(accountSpacesProvider),
        ref.read(spaceFilesProvider),
      )(account.id);
    }
    if (ref.mounted) state = const Unauthenticated();
  }

  /// Place occupée par l'espace local du compte connecté, ou `null`.
  Future<int?> localDataSize() async {
    final account = _currentAccount;
    if (account == null) return null;
    return await MeasureAccountSpace(
      ref.read(accountSpacesProvider),
      ref.read(spaceFilesProvider),
    )(account.id);
  }

  Account? get _currentAccount => switch (state) {
    Authenticated(:final account) || SessionExpired(:final account) => account,
    _ => null,
  };

  Future<void> _closeSpace() => ref.read(openSpaceHolderProvider).close();

  /// Google a refusé de rafraîchir la session de [account] : reconnexion
  /// nécessaire, sans rien perdre (US-AUTH-06).
  void sessionExpired(Account account) {
    if (state case Authenticated(account: final current)
        when current == account) {
      state = SessionExpired(account);
    }
  }
}
