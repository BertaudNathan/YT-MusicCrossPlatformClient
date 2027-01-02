# Cahier de recette — Paroles

Scénarios de US-LYRICS-01 ([cahier des charges](../cahier-des-charges.md)). Format :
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
