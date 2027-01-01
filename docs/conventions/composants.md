# Composants réutilisables et design system

- Un composant = un fichier = un test widget + un golden.
- Widgets `StatelessWidget` par défaut, paramétrés, sans dépendance à Riverpod ni à une feature
  (les données arrivent par paramètres, les actions par callbacks).
- Préférer extraire une classe widget plutôt qu'une méthode `_buildXxx()`.
- Constructeurs `const` partout où possible.
- Exemples attendus : `AppButton`, `AppIconButton`, `TrackTile`, `ArtworkImage`,
  `PlaybackControls`, `SeekBar`, `MiniPlayer`, `SwipeArea` (gestes de balayage), `EmptyState`, `ErrorState`, `LoadingSkeleton`.
- Mise en page responsive via breakpoints du design system (mobile / tablette / desktop) :
  sur un écran large (`hasSideNavigation` : ordinateur, tablette couchée), la barre latérale
  (`SideNavigation`) à gauche des pages et le mini-lecteur sous toute la largeur
  ([ADR 0038](../adr/0038-ecrans-larges.md)).
- Une page ne s'étire pas et ne se centre pas dans le vide sur un écran large : en-tête à côté de
  la liste (`SplitPage`), ou lignes sur plusieurs colonnes (`TileColumns`, `TileColumnsList`).
  Une action déjà dans la barre latérale n'est pas répétée par la page.

## Boutons d'action

- Les actions d'une page ou d'un en-tête sont de **vrais boutons visibles**, côte à côte, près
  de ce qu'elles concernent : pictogramme **et** texte quand il y a la place, pictogramme seul
  sinon (petit écran, texte agrandi). Composant : `AdaptiveActionButton`, qui choisit seul et
  garde le libellé en info-bulle et pour les lecteurs d'écran.
- Dans la colonne d'en-tête d'un écran large (`PageActions` dans `SplitPage`), elles sont rondes et
  sans texte, de teinte neutre, l'action principale plus grande au milieu ; une corbeille y garde
  son pictogramme rouge, sans fond rouge. Le libellé reste en info-bulle et au lecteur d'écran.
- Des actions voisines changent de forme ensemble. L'action principale est pleine (`primary`),
  les autres pleines en teinte douce (`tonal`).
- Un réglage à deux états (aléatoire d'une playlist) est un interrupteur : `AdaptiveActionButton`
  avec `toggled`, plein une fois activé, contour ou neutre sinon, état lu. Il ne déclenche rien
  d'autre.
- Toute corbeille a le rouge vif `danger`, distinct de la couleur principale : pleine
  (`AppButtonVariant.danger`), ou sans fond (`dangerText`) quand elle se répète à chaque ligne.
- Pas de menu « ⋮ » pour les actions d'une page. Il est réservé aux lignes d'une liste (un titre
  dans une file ou des résultats), où des boutons se répéteraient à chaque ligne, et aux actions
  secondaires d'une barre de sélection, après ses vrais boutons.
- Une action momentanément impossible est désactivée, pas cachée. Une action qui n'a pas de sens
  ici (modifier la playlist d'un autre) est absente.

## Icône de l'app

L'original est `app/tool/icon/logo.webp`. Les icônes des six plateformes en sont générées et ne se
modifient pas à la main : remplacer l'original, puis lancer `uv run app/tool/icon/generate.py`.
Le script respecte la zone visible de chaque système (masque d'Android, icône opaque d'iOS,
gabarit de macOS).
