# Cahier de recette — Hors connexion

Scénarios de US-OFFLINE-05 et US-OFFLINE-06, et de US-PLAYLIST-05 ([cahier des charges](../cahier-des-charges.md)), exécutés sur
appareil réel ([offline.md](../conventions/offline.md)). Format :
[tests.md](../conventions/tests.md).

## REC-OFFLINE-002 — Modifier une playlist hors-ligne, puis synchroniser

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux | Test auto : app/test/features/library/infrastructure/outbox_playlist_edits_test.dart, app/test/features/library/infrastructure/outbox_playlist_arrangement_test.dart, app/test/features/library/infrastructure/outbox_playlist_creations_test.dart, app/test/core/infrastructure/outbox/drift_outbox_test.dart

Préconditions : utilisateur connecté, une playlist du compte d'au moins trois titres, ouverte
une fois en ligne.

Étapes :

1. Passer en mode avion. Renommer la playlist, y ajouter un titre depuis les titres aimés,
   retirer un autre titre et monter le dernier en tête.
2. Créer une nouvelle playlist.
3. Fermer l'app et la relancer, toujours en mode avion, et rouvrir la playlist.
4. Quitter le mode avion et attendre que « Modifications à synchroniser » se vide.
5. Ouvrir la playlist sur music.youtube.com.
6. Refaire un déplacement hors-ligne, supprimer sur music.youtube.com le titre déplacé, puis
   quitter le mode avion.

Résultat attendu :

- Étapes 1 et 2 : chaque modification s'affiche tout de suite ; l'indicateur compte les
  modifications en attente.
- Étape 3 : la playlist est telle que modifiée, la nouvelle playlist est en tête de la
  bibliothèque.
- Étape 4 : tout est envoyé dans l'ordre ; « Tout est synchronisé. ».
- Étape 5 : nom, titres et ordre sont ceux de l'appareil ; la nouvelle playlist existe.
- Étape 6 : le déplacement est « Refusé par votre compte : non synchronisé », avec
  « Réessayer » et « Oublier » ; rien n'est perdu sans être montré.

Statut : ☐ OK ☐ KO — Version / date / testeur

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

## REC-OFFLINE-006 — Voir, réessayer et oublier les modifications pas encore synchronisées

Priorité : haute | Plateformes : toutes | Test auto : app/test/features/offline/presentation/pending_changes_page_test.dart, app/test/features/offline/presentation/pending_changes_bar_test.dart, app/test/core/routing/pending_changes_route_test.dart, app/test/core/infrastructure/outbox/drift_outbox_test.dart

Préconditions : utilisateur connecté, bibliothèque synchronisée, deux titres non aimés.

Étapes :

1. Passer en mode avion, aimer les deux titres depuis le lecteur plein écran.
2. Toucher « 2 modifications en attente » au-dessus du mini-lecteur.
3. Quitter le mode avion et rester sur la page.
4. Provoquer un refus (aimer un titre puis le supprimer de YouTube avant l'envoi, ou couper
   le jeton côté serveur) et rouvrir la page.
5. Toucher « Réessayer », puis, si le refus persiste, « Oublier ».

Résultat attendu :

- Étape 1 : « 2 modifications en attente » s'affiche au-dessus du mini-lecteur, sous le
  bandeau « Hors connexion ».
- Étape 2 : « Modifications à synchroniser » liste « Aimer « titre » » pour chacun, « En
  attente d'envoi », et rappelle qu'elles partiront au retour du réseau.
- Étape 3 : la liste se vide en quelques secondes ; « Tout est synchronisé. » ; l'indicateur
  disparaît.
- Étape 4 : « 1 modification non synchronisée » ; la modification est « Refusée par votre
  compte : non synchronisée », avec « Réessayer » et « Oublier ».
- Étape 5 : « Réessayer » la renvoie ; « Oublier » la retire, affiche « Modification
  oubliée. Votre compte garde sa version. » et la bibliothèque reprend la version du compte.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-OFFLINE-007 — Pochettes visibles sans réseau, oubliées à la déconnexion

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux | Test auto : app/test/core/infrastructure/artwork_cache_test.dart, app/test/features/auth/presentation/artwork_cache_guard_test.dart, app/test/core/ui/components/artwork_image_test.dart, app/test/app_test.dart

Préconditions : utilisateur connecté, bibliothèque synchronisée ; un album et un artiste
enregistrés ; une playlist ouverte une fois.

Étapes :

1. Parcourir les onglets de la bibliothèque, ouvrir l'album, l'artiste et la playlist.
2. Fermer l'app, passer en mode avion et la relancer.
3. Ouvrir les mêmes onglets et pages.
4. Faire défiler les titres aimés jusqu'à des titres jamais affichés.
5. Quitter le mode avion, se déconnecter en gardant les données et se reconnecter au même
   compte ; passer en mode avion avant d'ouvrir la bibliothèque, puis l'ouvrir.

Résultat attendu :

- Étape 3 : pochettes et photos s'affichent comme en ligne.
- Étape 4 : ces titres montrent le pictogramme à la place de leur pochette, sans erreur.
- Étape 5 : la bibliothèque est là, mais sans ses pochettes : elles ont été oubliées à la
  déconnexion. Elles reviennent au retour du réseau.

Statut : ☐ OK ☐ KO — Version / date / testeur
