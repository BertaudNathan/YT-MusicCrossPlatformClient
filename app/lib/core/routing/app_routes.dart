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

  /// Recherche dans le catalogue (US-SEARCH-01), pour les comptes connectés.
  static const search = '/search';

  /// File d'attente du lecteur.
  static const queue = '/queue';

  /// Lecteur plein écran (US-PLAYER-03).
  static const player = '/player';

  /// Réglages d'affichage (US-SETTINGS-01 à 03).
  static const settings = '/settings';

  /// Politique de confidentialité (US-PRIVACY-06).
  static const privacyPolicy = '/legal/privacy';

  /// Mentions légales (US-PRIVACY-06).
  static const legalNotice = '/legal/notice';

  /// Déclaration d'accessibilité (US-PRIVACY-06).
  static const accessibilityStatement = '/legal/accessibility';

  /// Paramètre qui mémorise la route demandée avant la connexion.
  static const fromParameter = 'from';

  /// Pages légales, lisibles dans tous les états de la session.
  static bool isPublic(String path) =>
      path == privacyPolicy ||
      path == legalNotice ||
      path == accessibilityStatement;

  /// Écrans de connexion, ouverts aux comptes non connectés.
  static bool isSignInGate(String path) => path == welcome || path == signIn;

  /// Écrans qui précèdent l'accès au contenu (connexion, démarrage).
  static bool isGate(String path) => isSignInGate(path) || path == starting;
}
