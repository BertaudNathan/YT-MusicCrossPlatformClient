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

  /// Bibliothèque du compte (US-LIBRARY-01).
  static const library = '/library';

  /// File d'attente du lecteur.
  static const queue = '/queue';

  /// Lecteur plein écran (US-PLAYER-03).
  static const player = '/player';

  /// Réglages d'affichage (US-SETTINGS-01 à 03).
  static const settings = '/settings';

  /// Statistiques d'écoute de l'année (US-STATS-03).
  static const stats = '/stats';

  /// Écoutes enregistrées, à relire ou à supprimer (US-PRIVACY-04).
  static const listeningHistory = '/listening-history';

  /// Rétrospective d'une année (US-STATS-04) ; l'année est validée par la
  /// route.
  static const retrospective = '/stats/:year/retrospective';

  /// Chemin de la rétrospective de [year].
  static String retrospectiveOf(int year) => '/stats/$year/retrospective';

  /// Page d'un album (US-LIBRARY-05) ; l'identifiant est validé par la page.
  static const album = '/albums/:albumId';

  /// Page d'un artiste (US-LIBRARY-05) ; l'identifiant est validé par la page.
  static const artist = '/artists/:artistId';

  /// Titres aimés du compte, présentés comme une playlist automatique.
  static const liked = '/liked';

  /// Page d'une playlist du compte (US-PLAYLIST-06) ; l'identifiant est
  /// validé par la route.
  static const playlist = '/playlists/:playlistId';

  /// Chemin de la page de la playlist [id].
  static String playlistOf(String id) =>
      '/playlists/${Uri.encodeComponent(id)}';

  /// Modifications pas encore envoyées au compte (US-OFFLINE-06).
  static const pendingChanges = '/pending-changes';

  /// Titres en cours de téléchargement et téléchargés, ouverts par la
  /// notification d'avancement.
  static const downloads = '/downloads';

  /// Chemin de la page de l'album [id].
  static String albumOf(String id) => '/albums/${Uri.encodeComponent(id)}';

  /// Chemin de la page de l'artiste [id].
  static String artistOf(String id) => '/artists/${Uri.encodeComponent(id)}';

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
