# Cahier de recette — Hors connexion

Scénarios de US-OFFLINE-05 ([cahier des charges](../cahier-des-charges.md)), exécutés sur
appareil réel ([offline.md](../conventions/offline.md)). Format :
[tests.md](../conventions/tests.md).

## REC-OFFLINE-004 — Bandeau hors connexion annoncé au lecteur d'écran

Priorité : critique | Plateformes : toutes | Test auto : app/test/features/offline/presentation/offline_banner_test.dart, app/test/core/routing/offline_banner_route_test.dart, app/test/core/domain/connectivity_test.dart, app/test/core/infrastructure/server_probe_test.dart

Préconditions : utilisateur connecté, réseau disponible, lecteur d'écran actif (TalkBack,
VoiceOver ou NVDA).

Étapes :

1. Ouvrir l'accueil, puis passer en mode avion.
2. Aller sur la recherche, puis sur la bibliothèque.
3. Quitter le mode avion.
4. Couper le serveur (ou le rendre injoignable) en gardant le réseau de l'appareil.
5. Rendre le serveur de nouveau joignable et attendre 30 secondes.

Résultat attendu :

- Étape 1 : au-dessus du mini-lecteur, le bandeau « Hors connexion. Seul le contenu gardé
  sur cet appareil est disponible. », avec une icône de nuage barré, est affiché et annoncé.
- Étape 2 : le bandeau reste affiché sur chaque page, sans être annoncé de nouveau.
- Étape 3 : le bandeau disparaît en quelques secondes ; « De nouveau en ligne » est
  annoncé. Une modification faite hors connexion (titre aimé) part aussitôt.
- Étape 4 : le bandeau apparaît en 5 secondes au plus après le prochain changement de
  réseau, ou au lancement de l'app.
- Étape 5 : le bandeau disparaît en 30 secondes au plus.

Statut : ☐ OK ☐ KO — Version / date / testeur
