import 'package:ytmusic_client/core/domain/failure.dart';

/// Raisons d'échec de la connexion ; le code est traduit dans la présentation.
final class SignInFailure extends Failure {
  const new _(super.code);

  /// Serveur injoignable (hors-ligne, coupure réseau).
  static const network = SignInFailure._('sign_in_network');

  /// Serveur ou Google indisponible.
  static const unavailable = SignInFailure._('sign_in_unavailable');

  /// L'utilisateur a refusé l'accès sur la page Google.
  static const denied = SignInFailure._('sign_in_denied');

  /// Le code a expiré avant d'être validé.
  static const expired = SignInFailure._('sign_in_expired');

  /// Le compte choisi n'a pas de chaîne YouTube.
  static const noChannel = SignInFailure._('sign_in_no_channel');

  /// L'utilisateur a quitté l'écran de connexion.
  static const cancelled = SignInFailure._('sign_in_cancelled');

  /// La session n'a pas pu être enregistrée sur l'appareil.
  static const storage = SignInFailure._('sign_in_storage');

  /// Réponse inattendue du serveur.
  static const unexpected = SignInFailure._('sign_in_unexpected');
}
