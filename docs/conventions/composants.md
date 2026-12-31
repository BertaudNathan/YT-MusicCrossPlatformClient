# Composants réutilisables et design system

- Un composant = un fichier = un test widget + un golden.
- Widgets `StatelessWidget` par défaut, paramétrés, sans dépendance à Riverpod ni à une feature
  (les données arrivent par paramètres, les actions par callbacks).
- Préférer extraire une classe widget plutôt qu'une méthode `_buildXxx()`.
- Constructeurs `const` partout où possible.
- Exemples attendus : `AppButton`, `AppIconButton`, `TrackTile`, `ArtworkImage`,
  `PlaybackControls`, `SeekBar`, `MiniPlayer`, `SwipeArea` (gestes de balayage), `EmptyState`, `ErrorState`, `LoadingSkeleton`.
- Mise en page responsive via breakpoints du design system (mobile / tablette / desktop) :
  barre de navigation en bas sur mobile, `NavigationRail` + panneau lecteur sur desktop/web.

## Boutons d'action

- Les actions d'une page ou d'un en-tête sont de **vrais boutons visibles**, côte à côte, près
  de ce qu'elles concernent : pictogramme **et** texte quand il y a la place, pictogramme seul
  sinon (petit écran, texte agrandi). Composant : `AdaptiveActionButton`, qui choisit seul et
  garde le libellé en info-bulle et pour les lecteurs d'écran.
- Des actions voisines changent de forme ensemble. L'action principale est pleine (`primary`),
  les autres pleines en teinte douce (`tonal`).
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
