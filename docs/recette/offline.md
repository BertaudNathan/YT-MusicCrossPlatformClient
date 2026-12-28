# Cahier de recette — Hors connexion

Scénarios de US-OFFLINE-02, 05 et 06, et de US-PLAYLIST-05 ([cahier des charges](../cahier-des-charges.md)), exécutés sur
appareil réel ([offline.md](../conventions/offline.md)). Format :
[tests.md](../conventions/tests.md).

## REC-OFFLINE-001 — Écouter une playlist téléchargée en mode avion

Priorité : critique | Plateformes : Android, iOS, Windows, macOS, Linux (web : étape 9) | Test auto : app/test/features/downloads/presentation/download_actions_test.dart, app/test/features/downloads/presentation/download_providers_test.dart, app/test/features/downloads/application/download_manager_test.dart, app/test/features/downloads/infrastructure/background_transfers_test.dart, app/test/features/downloads/infrastructure/file_download_vault_test.dart, app/test/features/library/presentation/library_download_list_test.dart, app/test/features/player/infrastructure/local_first_resolver_test.dart

Préconditions : utilisateur connecté, une playlist d'une dizaine de titres, rien de téléchargé.

Étapes :

1. Ouvrir la playlist et toucher « Télécharger ».
2. Pendant le téléchargement, passer en mode avion une minute, puis le quitter.
3. Mettre l'app en arrière-plan, la fermer, attendre une minute et la rouvrir.
4. Une fois tout téléchargé, passer en mode avion, relancer l'app et ouvrir la bibliothèque,
   onglet « Téléchargements ».
5. Lire un titre, avancer dans le morceau, passer au suivant, verrouiller l'écran.
6. Ouvrir le menu d'un titre non téléchargé et choisir « Télécharger ».
7. Dans le menu d'un titre téléchargé, choisir « Supprimer le téléchargement ».
8. Sur la page de la playlist, supprimer les téléchargements et confirmer.
9. Sur le web, choisir « Télécharger » dans le menu d'un titre.

Résultat attendu :

- Étape 1 : « N titres à télécharger » ; chaque titre montre son état, puis « Téléchargé » ; le
  bouton devient « Annuler le téléchargement (x/N) ».
- Étapes 2 et 3 : le téléchargement reprend sans action, sans recommencer les titres finis.
- Étape 4 : tous les titres sont là, avec pochette, artistes et album ; leur menu propose
  « Voir l'artiste » et « Voir l'album » dès que la bibliothèque les connaît (ADR 0027).
- Étape 5 : la lecture démarre en moins d'une seconde ; tout marche comme en ligne.
- Étape 6 : « Vous êtes hors connexion : télécharger demande du réseau. »
- Étape 7 : le titre quitte l'onglet « Téléchargements ».
- Étape 8 : après confirmation seulement, plus aucun titre de la playlist n'est téléchargé.
- Étape 9 : un message explique que le navigateur ne permet pas de télécharger.

Statut : ☐ OK ☐ KO — Version / date / testeur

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

## REC-OFFLINE-003 — Perdre le réseau pendant la lecture

Priorité : critique | Plateformes : Android, iOS, Windows, macOS, Linux | Test auto : app/test/features/player/application/playback_session_offline_test.dart, app/test/features/player/infrastructure/local_first_resolver_test.dart, app/test/features/offline/presentation/pending_changes_bar_test.dart

Préconditions : utilisateur connecté, une longue playlist dont deux titres seulement sont
téléchargés, ni le premier ni le dernier.

Étapes :

1. Lire la playlist depuis un titre non téléchargé, puis passer en mode avion et attendre la fin
   du titre.
2. Toucher « Titre suivant », puis « Titre précédent ».
3. Lire une liste dont aucun titre n'est téléchargé.
4. Aimer un titre.

Résultat attendu :

- Étape 1 : si la lecture est interrompue, « Vous êtes hors connexion. Ce titre nécessite une
  connexion. » s'affiche une seule fois ; la lecture passe au prochain titre téléchargé.
- Étape 2 : seuls les titres téléchargés sont proposés, sans message.
- Étape 3 : le même message, une seule fois, puis le lecteur s'arrête.
- Étape 4 : le titre est aimé tout de suite ; « 1 modification en attente » s'affiche au-dessus du
  mini-lecteur, sans écran d'erreur.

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

## REC-OFFLINE-005 — Retrouver ses téléchargements après une déconnexion

Priorité : critique | Plateformes : Android, iOS, Windows, macOS, Linux | Test auto : app/test/features/downloads/presentation/download_providers_test.dart, app/test/features/downloads/infrastructure/background_transfers_test.dart, app/test/android/backup_config_test.dart, app/test/ios/downloads_config_test.dart

Préconditions : deux comptes A et B ; connecté à A, trois titres téléchargés.

Étapes :

1. Lancer le téléchargement d'une playlist et se déconnecter aussitôt, en gardant les données.
2. Se connecter à B et ouvrir l'onglet « Téléchargements ».
3. Se déconnecter de B et se reconnecter à A.
4. Passer en mode avion et lire les trois titres.
5. Se déconnecter en effaçant les données de l'appareil, puis se reconnecter à A.

Résultat attendu :

- Étape 2 : aucun téléchargement de A n'est visible ni lisible.
- Étape 3 : les trois titres sont là, avec leurs images ; la playlist interrompue reprend.
- Étape 4 : les trois titres se lisent.
- Étape 5 : l'onglet « Téléchargements » est vide.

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

## REC-OFFLINE-008 — Télécharger en Wi-Fi uniquement, dans la qualité choisie

Priorité : haute | Plateformes : Android, iOS (qualité seule : Windows, macOS, Linux) | Test auto : app/test/features/downloads/presentation/download_settings_section_test.dart, app/test/features/downloads/presentation/download_providers_test.dart, app/test/features/downloads/infrastructure/background_transfers_test.dart

Préconditions : connecté ; Wi-Fi et données mobiles disponibles ; aucun téléchargement.

Étapes :

1. Ouvrir les réglages, section « Téléchargements ».
2. Couper le Wi-Fi, garder les données mobiles, et télécharger une playlist.
3. Fermer l'app, puis rallumer le Wi-Fi et patienter quelques minutes.
4. Rouvrir l'app et l'onglet « Téléchargements ».
5. Désactiver « Télécharger en Wi-Fi uniquement », choisir la qualité « Basse », couper le
   Wi-Fi et télécharger un autre titre.
6. Sur Windows, ouvrir la même section.
7. Avec TalkBack ou VoiceOver, parcourir la section.

Résultat attendu :

- Étape 1 : « Télécharger en Wi-Fi uniquement » est activé, la qualité est « Haute ».
- Étape 2 : les titres restent « en attente » ; aucune donnée mobile n'est consommée par
  l'app pour eux (réglages de consommation du téléphone).
- Étape 4 : les titres sont téléchargés.
- Étape 5 : le titre se télécharge en données mobiles, en qualité basse.
- Étape 6 : seule la qualité est proposée.
- Étape 7 : l'interrupteur est annoncé avec son état, chaque qualité avec son libellé.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-OFFLINE-009 — Notification d'avancement et page des téléchargements

Priorité : haute | Plateformes : Android, iOS, Windows | Test auto : app/test/features/downloads/presentation/download_notice_test.dart, app/test/features/downloads/infrastructure/local_download_notifications_test.dart, app/test/features/downloads/presentation/downloads_page_test.dart, app/test/core/routing/downloads_route_test.dart

Préconditions : connecté, en ligne ; notifications de l'app jamais autorisées ni refusées ;
aucun téléchargement.

Étapes :

1. Télécharger une playlist d'au moins dix titres.
2. Mettre l'app en arrière-plan et ouvrir le volet des notifications.
3. Pendant le lot, télécharger un autre titre.
4. Attendre la fin du lot, puis toucher la notification.
5. Relancer un téléchargement, fermer l'app depuis les apps récentes pendant le lot, puis
   toucher la notification restée affichée.
6. Se déconnecter pendant un lot.
7. Avec TalkBack, VoiceOver ou Narrateur, parcourir la page des téléchargements.

Résultat attendu :

- Étape 1 : la permission des notifications est demandée (Android 13+, iOS), une seule fois.
- Étape 2 : « Téléchargement de N titres », « x sur N · p % », barre de progression sur
  Android et Windows ; aucun son, aucun nom de titre ni d'artiste.
- Étape 3 : le titre rejoint le lot (N augmente).
- Étape 4 : « N titres téléchargés » (avec les échecs s'il y en a) ; la page des
  téléchargements s'ouvre, sections « En cours », « En échec », « Téléchargés ».
- Étape 5 : l'app s'ouvre sur la page des téléchargements ; sur Android, une notification
  laissée sans nouvelle disparaît seule au bout de 10 minutes.
- Étape 6 : la notification disparaît.
- Étape 7 : chaque section est annoncée avec son nombre, chaque titre avec son état.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-OFFLINE-010 — Espace occupé, limite de stockage et suppression

Priorité : moyenne | Plateformes : Android, iOS, Windows, macOS, Linux | Test auto : app/test/features/downloads/domain/download_room_test.dart, app/test/features/downloads/application/download_storage_test.dart, app/test/features/downloads/presentation/download_storage_choices_test.dart, app/test/features/downloads/presentation/downloads_page_test.dart

Préconditions : connecté, en ligne, en Wi-Fi ; plus de 1 Go de titres téléchargés, dont un
écouté à l'instant.

Étapes :

1. Ouvrir les réglages, section « Téléchargements ».
2. Choisir la limite « 1 Go », puis « Annuler ».
3. Choisir de nouveau « 1 Go », puis « Baisser et supprimer ».
4. Télécharger un autre titre.
5. Télécharger une playlist de plus de 1 Go.
6. Toucher « Espace occupé par les téléchargements ».
7. « Supprimer tous les téléchargements », et confirmer.
8. Avec TalkBack ou VoiceOver, parcourir la section et la page.

Résultat attendu :

- Étape 1 : l'espace occupé est affiché ; la limite est « Sans limite ».
- Étape 2 : le nombre de titres à supprimer est annoncé ; après « Annuler », rien ne change.
- Étape 3 : l'espace occupé passe sous 1 Go ; le titre écouté à l'instant est gardé.
- Étape 4 : le titre est téléchargé ; l'espace occupé reste sous 1 Go.
- Étape 5 : le téléchargement s'arrête à la limite ; les titres restants sont « En échec ».
- Étape 6 : la page montre l'espace occupé et explique les titres refusés.
- Étape 7 : la page est vide ; la bibliothèque du compte n'a pas changé.
- Étape 8 : chaque limite est annoncée avec son état, le titre refusé avec sa raison.

Statut : ☐ OK ☐ KO — Version / date / testeur
