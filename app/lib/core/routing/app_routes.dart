/// Chemins des routes, centralisés.
abstract final class AppRoutes {
  /// Accueil public et point d'entrée de la connexion.
  static const welcome = '/';

  /// Écran affiché pendant la restauration de la session.
  static const starting = '/starting';

  /// Accueil du contenu, réservé aux comptes connectés.
  static const home = '/home';

  /// Paramètre qui mémorise la route demandée avant la connexion.
  static const fromParameter = 'from';

  /// Écrans qui précèdent l'accès au contenu (connexion, démarrage).
  static bool isGate(String path) => path == welcome || path == starting;
}
