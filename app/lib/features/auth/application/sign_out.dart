import 'dart:async';

import 'package:ytmusic_client/features/auth/domain/session_store.dart';
import 'package:ytmusic_client/features/auth/domain/token_revoker.dart';

/// Déconnexion (US-AUTH-05) : efface la session de l'appareil, puis demande à
/// Google de révoquer l'accès, sans l'attendre : hors-ligne, la déconnexion
/// reste immédiate (docs/conventions/auth.md).
final class SignOut {
  const new(this._store, this._revoker);

  final SessionStore _store;
  final TokenRevoker _revoker;

  Future<void> call() async {
    final session = await _store.read();
    await _store.clear();
    final tokens = session?.tokens;
    // Révoquer le jeton de rafraîchissement met fin à toute l'autorisation.
    final token = tokens?.refreshToken ?? tokens?.accessToken;
    if (token != null) unawaited(_revoker.revoke(token));
  }
}
