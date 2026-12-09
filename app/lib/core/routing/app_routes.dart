/// Chemins des routes, centralisés.
abstract final class AppRoutes {
  /// Accueil public et point d'entrée de la connexion.
  static const welcome = '/';

  /// Connexion par code (US-AUTH-01).
  static const signIn = '/sign-in';

  /// Écran affiché pendant la restauration de la session.
  static const starting = '/starting';

  /// Accueil du contenu, réservé aux comptes connectés.
  static const home = '/home';

  /// Paramètre qui mémorise la route demandée avant la connexion.
  static const fromParameter = 'from';

  /// Écrans de connexion, ouverts aux comptes non connectés.
  static bool isSignInGate(String path) => path == welcome || path == signIn;

  /// Écrans qui précèdent l'accès au contenu (connexion, démarrage).
  static bool isGate(String path) => isSignInGate(path) || path == starting;
}
