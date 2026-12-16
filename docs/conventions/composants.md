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
