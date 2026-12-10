/// Révocation de l'accès de l'app au compte Google, à la déconnexion.
abstract interface class TokenRevoker {
  /// Demande la révocation, au mieux : hors-ligne ou en cas de panne, rien
  /// n'est signalé (les jetons sont de toute façon effacés de l'appareil).
  Future<void> revoke(String token);
}
