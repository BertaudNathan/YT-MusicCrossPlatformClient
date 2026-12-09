/// Vérifie en ligne que la session restaurée est toujours acceptée par
/// Google, pour détecter tôt un jeton révoqué (US-AUTH-06).
abstract interface class SessionProbe {
  /// Ne lève jamais : hors-ligne, la vérification attend le prochain
  /// lancement.
  Future<void> confirm();
}
