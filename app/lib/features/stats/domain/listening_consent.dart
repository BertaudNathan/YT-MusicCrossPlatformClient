/// Ce que l'utilisateur a décidé pour son historique d'écoute
/// (US-PRIVACY-01 et 02). Rien n'est enregistré sans [allowed].
enum ListeningConsent {
  /// Pas d'espace où l'enregistrer (web), espace en cours d'ouverture, ou
  /// choix illisible.
  unavailable,

  /// Pas encore informé : la question est posée.
  unasked,

  /// Enregistrer.
  allowed,

  /// Ne pas enregistrer.
  refused;

  /// Traduit un choix enregistré, `null` s'il n'a jamais été fait.
  static ListeningConsent of({required bool? allowed}) => switch (allowed) {
    null => unasked,
    true => ListeningConsent.allowed,
    false => refused,
  };
}

/// Choix gardé avec les données du compte : chacun a le sien.
abstract interface class ListeningConsentStore {
  /// Choix enregistré, ou `null` si la question n'a pas eu de réponse.
  Future<bool?> load();

  Future<void> save({required bool allowed});
}
