# Cahier de recette — Paroles

Scénarios de US-LYRICS-01 à 03 ([cahier des charges](../cahier-des-charges.md)). Format :
[tests.md](../conventions/tests.md).

## REC-LYRICS-001 — Lire les paroles du titre en cours

Priorité : moyenne | Plateformes : toutes | Test auto : app/test/features/lyrics/presentation/lyrics_panel_test.dart, app/test/features/lyrics/infrastructure/http_lyrics_test.dart, server/tests/api/test_lyrics_routes.py, server/tests/infrastructure/test_ytmusic_lyrics.py, server/tests/infrastructure/test_lrclib_archive.py

Préconditions : utilisateur connecté, réseau disponible, une file de deux chansons connues
suivies d'un morceau instrumental, la première en lecture ; lecteur d'écran actif pour
l'étape 7.

Étapes :

1. Ouvrir le lecteur plein écran et toucher « Paroles ».
2. Faire défiler le texte jusqu'au bout ; sur ordinateur, aussi au clavier (Tab jusqu'au
   texte, puis Page suivante).
3. Passer au titre suivant, puis au morceau instrumental.
4. Toucher « File d'attente », puis « Paroles » deux fois.
5. Rouvrir les paroles, réduire le lecteur, le rouvrir ; relancer l'app et le rouvrir.
6. Passer en mode avion et changer de titre ; rétablir le réseau et toucher « Réessayer ».
7. Avec le lecteur d'écran, parcourir le panneau.
8. Lire « It's 2013 Again » puis « Object of Affection » de Jamie Paige, paroles ouvertes.

Résultat attendu :

- Étape 1 : les paroles s'ouvrent à droite (écran large) ou sur le bas du lecteur
  (téléphone) ; les commandes restent visibles et la musique continue.
- Étape 2 : tout le texte défile ; la source est citée à la fin.
- Étape 3 : les paroles suivent le titre, depuis leur début, sans montrer celles du
  précédent ; « Pas de paroles pour ce titre. » pour l'instrumental.
- Étape 4 : la file remplace les paroles ; puis les paroles la remplacent et se ferment.
- Étape 5 : le panneau est toujours ouvert, à chaque fois.
- Étape 6 : « Vous êtes hors connexion. Les paroles nécessitent une connexion. », puis les
  paroles s'affichent.
- Étape 7 : « Paroles » est annoncé comme un bouton, sélectionné ou non, puis comme un titre ;
  les paroles sont lues ligne par ligne.
- Étape 8 : les paroles s'affichent, avec « Source : LRCLIB » à la fin.

Critères d'accessibilité : cibles ≥ 48 dp, contraste ≥ 4,5:1 en clair et en sombre ; rien n'est
coupé avec un texte agrandi à 200 % sur un petit téléphone.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LYRICS-002 — Suivre les paroles avec la musique

Priorité : moyenne | Plateformes : toutes | Test auto : app/test/features/lyrics/presentation/synced_lyrics_test.dart, app/test/features/lyrics/domain/lyrics_test.dart, server/tests/application/test_read_lyrics.py

Préconditions : utilisateur connecté, réseau disponible, une chanson connue en lecture, dont les
paroles sont minutées ; lecteur d'écran actif pour l'étape 7 seulement.

Étapes :

1. Ouvrir « Paroles » au milieu de la chanson et écouter quelques lignes.
2. Toucher une ligne plus loin ; sur ordinateur, aussi au clavier (Tab, puis Entrée).
3. Faire défiler soi-même le texte, puis ne plus y toucher pendant cinq secondes.
4. Toucher « Suivre la musique », écouter, relancer l'app, puis le toucher à nouveau.
5. Mettre en pause, puis déplacer la barre de progression.
6. Activer la réduction des animations et écouter quelques lignes.
7. Avec le lecteur d'écran, parcourir les lignes pendant la lecture.

Résultat attendu :

- Étape 1 : la ligne chantée est en gras et reste en vue ; le texte avance avec la musique.
- Étape 2 : la musique reprend au début de la ligne touchée.
- Étape 3 : le texte reste où il a été laissé, puis revient à la ligne chantée.
- Étape 4 : la ligne chantée change toujours mais rien ne défile ; le choix est gardé après le
  relancement ; activé à nouveau, le texte revient aussitôt à la ligne chantée.
- Étape 5 : la ligne en gras suit la nouvelle position.
- Étape 6 : le texte passe d'une ligne à l'autre sans glisser.
- Étape 7 : rien n'est annoncé quand la ligne change et le texte ne défile pas seul ; chaque
  ligne est un bouton, la ligne chantée est « sélectionnée ».

Critères d'accessibilité : lignes et bouton ≥ 48 dp, contraste ≥ 4,5:1 en clair et en sombre ; la
ligne chantée ne se distingue pas par sa seule couleur.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LYRICS-003 — Lire les paroles des titres téléchargés sans réseau

Priorité : moyenne | Plateformes : Android, iOS, Windows, macOS, Linux | Test auto : app/test/features/lyrics/application/keep_lyrics_test.dart, app/test/features/lyrics/infrastructure/drift_lyrics_store_test.dart, app/test/features/lyrics/presentation/kept_lyrics_test.dart, app/test/features/downloads/presentation/download_settings_section_test.dart

Préconditions : utilisateur connecté, réseau disponible ; un titre téléchargé avant cette
version et deux autres pas encore téléchargés, tous avec des paroles.

Étapes :

1. Ouvrir les réglages et lire la section « Téléchargements ».
2. Télécharger un titre, attendre une minute, passer en mode avion, lire ce titre puis
   l'ancien, paroles ouvertes.
3. Rétablir le réseau, couper « Télécharger les paroles avec les titres », télécharger l'autre
   titre, passer en mode avion et lire les deux titres, paroles ouvertes.
4. Rétablir le réseau, supprimer le premier téléchargement, relire le titre en mode avion.

Résultat attendu :

- Étape 1 : « Télécharger les paroles avec les titres » est activé.
- Étape 2 : les paroles des deux titres s'affichent et suivent la musique.
- Étape 3 : le premier titre a toujours ses paroles ; l'autre indique « Vous êtes hors
  connexion. Les paroles nécessitent une connexion. ».
- Étape 4 : le titre ne se lit plus et ses paroles ne s'affichent pas.

Critères d'accessibilité : l'interrupteur est annoncé avec son titre et son état.

Statut : ☐ OK ☐ KO — Version / date / testeur
