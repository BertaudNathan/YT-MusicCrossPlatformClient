import 'package:ytmusic_client/core/domain/failure.dart';
import 'package:ytmusic_client/core/domain/result.dart';

/// Fournit le jeton d'accès des requêtes authentifiées au serveur.
///
/// Défini dans `core` pour que le client HTTP ne dépende d'aucune feature ;
/// la feature auth l'implémente.
abstract interface class AccessTokenSource {
  /// Jeton d'accès valide, rafraîchi au besoin.
  Future<Result<String, Failure>> accessToken();

  /// Jeton qui remplace [rejected], refusé par le serveur.
  Future<Result<String, Failure>> renewAfterRejection(String rejected);
}
