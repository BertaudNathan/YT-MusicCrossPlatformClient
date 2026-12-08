import 'package:meta/meta.dart';
import 'package:ytmusic_client/features/auth/domain/account.dart';

/// État de connexion (glossaire : AuthState). Seul [Authenticated] donne
/// accès au contenu (CLAUDE.md, règle 9 ; docs/conventions/auth.md).
@immutable
sealed class AuthState {
  const new();

  /// Vrai si les écrans de contenu sont accessibles.
  bool get canAccessContent => this is Authenticated;
}

/// Session en cours de restauration au démarrage.
final class Unknown extends AuthState {
  const new();

  @override
  bool operator ==(Object other) => other is Unknown;

  @override
  int get hashCode => (Unknown).hashCode;
}

/// Aucun compte connecté.
final class Unauthenticated extends AuthState {
  const new();

  @override
  bool operator ==(Object other) => other is Unauthenticated;

  @override
  int get hashCode => (Unauthenticated).hashCode;
}

/// Compte connecté, y compris hors-ligne avec un jeton expiré.
final class Authenticated extends AuthState {
  const new(this.account);

  /// Compte actif.
  final Account account;

  @override
  bool operator ==(Object other) =>
      other is Authenticated && other.account == account;

  @override
  int get hashCode => Object.hash(Authenticated, account);
}

/// Rafraîchissement refusé par Google : reconnexion nécessaire, l'espace
/// local du compte est conservé.
final class SessionExpired extends AuthState {
  const new(this.account);

  /// Compte dont la session a expiré.
  final Account account;

  @override
  bool operator ==(Object other) =>
      other is SessionExpired && other.account == account;

  @override
  int get hashCode => Object.hash(SessionExpired, account);
}
