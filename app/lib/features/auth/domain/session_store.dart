import 'package:meta/meta.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';
import 'package:ytmusic_client/features/auth/domain/session_tokens.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';

/// Session gardée sur l'appareil : compte et jetons.
@immutable
final class StoredSession {
  const new({required this.account, required this.tokens});

  /// Compte connecté.
  final Account account;

  /// Jetons de la session.
  final SessionTokens tokens;

  @override
  bool operator ==(Object other) =>
      other is StoredSession &&
      other.account == account &&
      other.tokens == tokens;

  @override
  int get hashCode => Object.hash(account, tokens);

  @override
  String toString() => 'StoredSession(***)';
}

/// Stockage sécurisé de la session (Keychain, Keystore…), lisible hors-ligne.
abstract interface class SessionStore {
  /// Session enregistrée, ou `null` si aucune ou illisible.
  Future<StoredSession?> read();

  /// Enregistre la session.
  Future<Result<void, SignInFailure>> save(StoredSession session);

  /// Supprime la session.
  Future<void> clear();
}
