/// Tailles et espacements du design system (en dp).
abstract final class AppSizes {
  /// Cible tactile minimale (Material, WCAG 2.5.5).
  static const double minTapTarget = 48;

  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 16;
  static const double spaceLg = 24;
  static const double spaceXl = 32;

  /// Distance au-delà de laquelle un balayage compte (`SwipeArea`).
  static const double swipeDistance = 64;

  /// Vitesse (dp/s) au-delà de laquelle un balayage court compte quand même.
  static const double swipeVelocity = 300;

  /// Ombre de ce qui flotte au-dessus de la page.
  static const double elevationRaised = 6;

  /// Épaisseur de chaque ton du contour de focus (WCAG 2.4.13 : 2 au moins).
  static const double focusRingWidth = 2;

  static const double radiusSm = 4;
  static const double radiusMd = 12;
  static const double radiusLg = 24;

  /// Côté d'une vignette au fil d'une ligne de texte.
  static const double artworkXs = 32;

  /// Côté d'une pochette dans une liste.
  static const double artworkSm = 56;

  /// Côté maximal de la pochette du lecteur plein écran.
  static const double artworkLg = 480;

  /// Côté maximal de la même pochette sur un écran en paysage.
  static const double artworkXl = 720;

  /// Pochette en tête d'une page d'album.
  static const double artworkMd = 192;

  /// La même en tête de la colonne de gauche d'une page en deux colonnes.
  static const double artworkWide = 272;

  /// Photo à côté du nom, en tête d'une page d'artiste.
  static const double artworkProfile = 128;

  /// Icônes des commandes principales du lecteur plein écran.
  static const double iconLg = 40;

  /// En deçà (téléphone, fenêtre étroite), la mise en page est compacte
  /// (Material : « compact window size class »).
  static const double compactWidth = 600;

  /// En deçà, un écran est trop bas pour la grande pochette du lecteur ou
  /// une barre latérale (téléphone couché, moitié laissée par la file).
  static const double shortHeight = 460;

  /// Au-delà, un panneau latéral se place à côté du contenu au lieu de le
  /// recouvrir (Material : « expanded window size class »).
  static const double expandedWidth = 840;

  /// Largeur d'un panneau latéral (file d'attente).
  static const double sidePanelWidth = 360;

  /// Action principale ronde, au milieu des autres.
  static const double primaryAction = 64;

  /// Largeur de la colonne d'en-tête d'une page en deux colonnes.
  static const double headerColumnWidth = 360;

  /// Largeur maximale d'une liste à côté de son en-tête.
  static const double maxListWidth = 960;

  /// Largeur minimale d'une colonne de lignes : deux dès [expandedWidth].
  static const double tileColumnWidth = expandedWidth / 2;

  /// Largeur de la barre de navigation latérale.
  static const double sideNavigationWidth = 264;

  /// Hauteur gardée au lecteur quand la file le recouvre : titre, position et
  /// commandes.
  static const double coveredBodyHeight = 240;

  /// Largeur maximale du contenu textuel, pour la lisibilité sur grand écran.
  static const double maxContentWidth = 480;

  /// Largeur maximale d'un texte long (environ 80 caractères par ligne).
  static const double maxReadingWidth = 720;

  /// Largeur maximale d'une boîte de dialogue (Material 3).
  static const double dialogMaxWidth = 560;

  /// Côté de la zone de recadrage d'une image, au plus.
  static const double cropViewport = 320;
}
