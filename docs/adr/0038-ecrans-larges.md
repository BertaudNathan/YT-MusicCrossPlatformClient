# ADR 0038 — Barre latérale et pages en deux colonnes sur les écrans larges

- Statut : accepté
- Date : 2027-01-01

## Contexte

L'app affichait sur ordinateur et tablette couchée la mise en page du téléphone : une colonne
centrée, la bibliothèque et les playlists à deux pages de distance, des icônes dans la barre de
l'accueil. La demande : une barre latérale et des pages qui occupent un écran en paysage, comme
YouTube Music.

## Décision

- **Barre latérale** (`SideNavigation`) à gauche des pages du compte, à partir de 840 dp de large
  et 460 dp de haut : Accueil, Rechercher, Bibliothèque, Paramètres, « Créer une playlist », puis
  les playlists gardées sur l'appareil, titres aimés en tête. Elle est posée par la coque des pages
  du compte (`ShellRoute`) : elle ne se recharge pas d'une page à l'autre, et reste derrière la
  garde d'authentification. Le lecteur plein écran ne l'a pas.
- **Navigation** : une ligne de la barre remplace la page affichée, pour que passer d'une playlist à
  l'autre n'empile pas les pages ; « Retour » ramène à la précédente. Une page qui retient le retour
  (titres d'une playlist en cours de modification) reste dessous, intacte.
- **Pages** : playlist, titres aimés, album et artiste ont leur en-tête dans une colonne fixe et
  leur liste à côté (`SplitPage`), les actions en boutons ronds sans texte (`PageActions`). Les playlists, albums et artistes de la bibliothèque, et les
  sections d'un artiste, se rangent sur deux ou trois colonnes.
- **Lecteur plein écran** : mise en page choisie selon la place qu'il reçoit (debout, couché, réduit
  par la file), pas selon l'appareil.

`NavigationRail`, prévu au départ, est écarté : il ne montre que des icônes et un libellé court,
pas une liste de playlists qui défile.

## Conséquences

- Les seuils sont dans `AppSizes` ; un nouvel écran de liste utilise `SplitPage` ou
  `TileColumnsList` au lieu de `readableWidth`.
- Tablette debout, téléphone et petite fenêtre gardent la mise en page du téléphone.
- L'ouverture de l'app sur un écran large synchronise la bibliothèque une fois, pour la barre.
