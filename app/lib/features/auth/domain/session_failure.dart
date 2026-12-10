import 'package:ytmusic_client/core/domain/failure.dart';

/// Raisons pour lesquelles la session ne fournit pas de jeton d'accès valide.
final class SessionFailure extends Failure {
  const new _(super.code);

  /// Google refuse le rafraîchissement (jeton révoqué, mot de passe changé) :
  /// reconnexion nécessaire (US-AUTH-06).
  static const expired = SessionFailure._('session_expired');

  /// Serveur injoignable : la session reste ouverte, réessai plus tard.
  static const network = SessionFailure._('session_network');

  /// Serveur ou Google indisponible : la session reste ouverte.
  static const unavailable = SessionFailure._('session_unavailable');

  /// Réponse inattendue du serveur.
  static const unexpected = SessionFailure._('session_unexpected');
}
