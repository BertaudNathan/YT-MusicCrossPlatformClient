import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/domain/session_store.dart';

/// Rouvre la session enregistrée au démarrage, sans réseau (US-AUTH-03).
///
/// Un jeton d'accès expiré ne déconnecte pas : il sera rafraîchi au retour du
/// réseau (docs/conventions/auth.md).
final class RestoreSession {
  const new(this._store);

  final SessionStore _store;

  Future<AuthState> call() async {
    final session = await _store.read();
    return session == null
        ? const Unauthenticated()
        : Authenticated(session.account);
  }
}
