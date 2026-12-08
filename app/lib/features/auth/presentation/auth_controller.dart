import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/application/restore_session.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';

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
    if (ref.mounted && state is Unknown) state = restored;
  }

  /// Un compte vient de se connecter.
  void signedIn(Account account) => state = Authenticated(account);

  /// Le compte s'est déconnecté.
  void signedOut() => state = const Unauthenticated();
}
