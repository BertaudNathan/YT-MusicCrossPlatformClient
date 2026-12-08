import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';

/// État de connexion courant, lu par la garde du routeur.
final authStateProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// Tient l'état de connexion de l'app.
class AuthController extends Notifier<AuthState> {
  // La restauration de session (stockage sécurisé) arrive avec la connexion
  // par code : l'état initial deviendra alors `Unknown`.
  @override
  AuthState build() => const Unauthenticated();

  /// Un compte vient de se connecter.
  void signedIn(Account account) => state = Authenticated(account);

  /// Le compte s'est déconnecté.
  void signedOut() => state = const Unauthenticated();
}
