# Cahier de recette — Accueil et découverte

Scénarios de US-HOME-02 ([cahier des charges](../cahier-des-charges.md)). Format :
[tests.md](../conventions/tests.md).

## REC-HOME-001 — Lancer la radio d'un titre ou d'un artiste

Priorité : moyenne | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/search/presentation/start_radio_test.dart, app/test/features/search/presentation/radio_launcher_test.dart, app/test/features/search/infrastructure/http_radios_test.dart, server/tests/api/test_radio_routes.py

Préconditions : utilisateur connecté, réseau disponible, un titre en lecture ; lecteur d'écran
actif pour l'étape 5.

Étapes :

1. Rechercher « get lucky », ouvrir le menu « ⋮ » du titre et choisir « Lancer la radio ».
2. Ouvrir la file d'attente.
3. Ouvrir la page de l'artiste Daft Punk et toucher « Lancer la radio ».
4. Passer en mode avion et recommencer l'étape 3.
5. Avec le lecteur d'écran, parcourir l'en-tête de la page de l'artiste.

Résultat attendu :

- Étape 1 : « Radio à partir de Get Lucky… » s'affiche et la musique en cours continue ; puis
  la radio la remplace et commence par « Get Lucky ».
- Étape 2 : la file contient une cinquantaine de titres proches, sans doublon.
- Étape 3 : la file est remplacée par des titres de Daft Punk et d'artistes proches.
- Étape 4 : « Vous êtes hors connexion. Lancer une radio nécessite une connexion. » ; la file
  ne change pas.
- Étape 5 : « Lancer la radio » et « Enregistrer dans la bibliothèque » sont annoncés comme
  des boutons ; le message d'attente est lu.

Critères d'accessibilité : cibles ≥ 48 dp, contraste ≥ 4,5:1 en clair et en sombre ; rien n'est
coupé avec un texte agrandi à 200 % sur un petit téléphone.

Statut : ☐ OK ☐ KO — Version / date / testeur
