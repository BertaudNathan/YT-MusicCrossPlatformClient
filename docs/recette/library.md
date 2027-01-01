# Cahier de recette — Bibliothèque et pages du catalogue

Scénarios de US-LIBRARY-01, US-LIBRARY-02, US-LIBRARY-05, US-OFFLINE-01 et US-PLAYLIST-06 ([cahier des charges](../cahier-des-charges.md)). Format :
[tests.md](../conventions/tests.md).

## REC-LIBRARY-001 — Explorer un album puis son artiste

Priorité : haute | Plateformes : toutes | Test auto : app/test/features/search/presentation/album_page_test.dart, app/test/features/search/presentation/artist_page_test.dart, app/test/core/routing/catalog_page_route_test.dart, server/tests/api/test_page_routes.py

Préconditions : utilisateur connecté, réseau disponible, lecteur d'écran actif pour l'étape 5.

Étapes :

1. Rechercher « random access memories » et toucher l'album « Random Access Memories ».
2. Toucher « Lire ».
3. Toucher « Get Lucky ».
4. Toucher « Daft Punk » sous le titre de l'album.
5. Avec le lecteur d'écran, parcourir la page de l'artiste.
6. Toucher un album de la section « Albums ».

Résultat attendu :

- Étape 1 : la page de l'album s'ouvre : pochette nette, titre, « Daft Punk », année, puis
  les titres numérotés dans l'ordre de l'album.
- Étape 2 : le premier titre se lance ; la file contient tous les titres de l'album.
- Étape 3 : « Get Lucky » se lance ; les titres suivants de l'album suivent dans la file.
- Étape 4 : la page de l'artiste s'ouvre : photo ronde à gauche, nom à droite, puis « Titres
  populaires », « Albums » et « Singles et EP » (4 éléments chacun, puis « Tout afficher »),
  et enfin « À propos » : la présentation sur 4 lignes, puis « Lire la suite ».
- Étape 5 : le nom de l'artiste et chaque section sont annoncés comme titres ; le lien vers
  l'artiste de l'album était annoncé « Ouvrir la page de Daft Punk ».
- Étape 6 : la page de cet album s'ouvre ; le retour ramène à l'artiste, puis à l'album, puis
  à la recherche.

Critères d'accessibilité : cibles ≥ 48 dp, contraste ≥ 4,5:1 en clair et en sombre ; chaque
titre, album et lien s'atteint au clavier (Tab) et s'ouvre avec Entrée ou Espace ; le menu
d'un titre propose « Lire ensuite » et « Ajouter à la file ».

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-002 — Page d'album sans réseau ou introuvable

Priorité : moyenne | Plateformes : toutes | Test auto : app/test/features/search/presentation/album_page_test.dart, app/test/features/search/infrastructure/http_catalog_pages_test.dart, server/tests/infrastructure/test_ytmusic_catalog.py

Préconditions : utilisateur connecté, une recherche « daft punk » affichée.

Étapes :

1. Passer en mode avion et toucher un album des résultats jamais ouvert.
2. Réactiver le réseau et toucher « Réessayer ».
3. Ouvrir une adresse d'album invalide (web : `/albums/inconnu`).

Résultat attendu :

- Étape 1 : pas de plantage ni d'attente sans fin : « Vous êtes hors connexion. Cette page
  nécessite une connexion. » et un bouton « Réessayer ».
- Étape 2 : la page de l'album s'affiche.
- Étape 3 : « Cette page n'existe plus sur YouTube Music. », sans « Réessayer ».

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-003 — Ouvrir l'album et l'artiste d'un titre

Priorité : haute | Plateformes : toutes | Test auto : app/test/core/ui/components/credits_text_test.dart, app/test/core/routing/catalog_page_route_test.dart, app/test/features/search/presentation/album_page_test.dart, app/test/core/ui/components/mini_player_test.dart

Préconditions : utilisateur connecté, réseau disponible, lecteur d'écran actif pour l'étape 5.

Étapes :

1. Rechercher « get lucky » ; dans la ligne du titre, cliquer sur « Random Access Memories ».
2. Revenir, ouvrir le menu « ⋮ » du titre et choisir « Voir l'artiste ».
3. Lancer le titre ; dans le mini-lecteur, cliquer sur « Daft Punk ».
4. Ouvrir le lecteur plein écran et cliquer sur le nom de l'album.
5. Avec le lecteur d'écran, sur le mini-lecteur, ouvrir la liste des actions.
6. Dans la file d'attente, ouvrir le menu « ⋮ » d'un titre.

Résultat attendu :

- Étape 1 : la page de l'album s'ouvre ; le titre ne s'est pas lancé.
- Étape 2 : la page de l'artiste s'ouvre.
- Étape 3 : le mini-lecteur affiche « Daft Punk · Random Access Memories » ; la page de
  l'artiste s'ouvre.
- Étape 4 : la page de l'album s'ouvre.
- Étape 5 : « Voir l'artiste » et « Voir l'album » sont proposées et ouvrent leur page.
- Étape 6 : le menu propose « Voir l'album » et « Voir l'artiste » après les actions de la
  file.

Critères d'accessibilité : à la souris, le nom survolé est souligné et le pointeur devient une
main ; chaque lien a son équivalent dans le menu ou dans les actions du lecteur d'écran.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-004 — Pages déjà vues : instantanées, même sans réseau

Priorité : moyenne | Plateformes : toutes | Test auto : app/test/features/search/infrastructure/http_catalog_pages_test.dart, app/test/features/search/infrastructure/kept_catalog_pages_test.dart

Préconditions : utilisateur connecté, réseau disponible.

Étapes :

1. Ouvrir la page d'un album, revenir, puis la rouvrir.
2. Fermer l'app, passer en mode avion, relancer l'app et rouvrir le même album depuis les
   recherches récentes.
3. Ouvrir 11 pages album ou artiste différentes, puis, en mode avion, rouvrir la première.

Résultat attendu :

- Étape 1 : la page s'affiche aussitôt, sans indicateur de chargement.
- Étape 2 : la page s'affiche, sans message d'erreur.
- Étape 3 : « Vous êtes hors connexion. Cette page nécessite une connexion. » : seules les
  10 dernières pages sont gardées.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-005 — Retrouver sa bibliothèque

Priorité : critique | Plateformes : toutes | Test auto : app/test/features/library/presentation/library_page_test.dart, app/test/core/routing/library_route_test.dart, server/tests/api/test_library_route.py, server/tests/infrastructure/test_youtube_library.py

Préconditions : utilisateur connecté à un compte qui a au moins une playlist privée et des
titres aimés sur music.youtube.com (dont une vidéo hors musique), réseau disponible,
lecteur d'écran actif pour l'étape 5.

Étapes :

1. Depuis l'accueil, toucher « Bibliothèque ».
2. Regarder l'onglet « Playlists ».
3. Toucher « Titres aimés », en tête des playlists, puis le deuxième titre.
4. Dans le menu « ⋮ » d'un titre aimé, choisir « Ajouter à la file ».
5. Toucher « Synchroniser la bibliothèque ».

Résultat attendu :

- Étape 1 : « Synchronisation de votre bibliothèque… » est affiché et annoncé, puis
  « Synchronisée le *date* à *heure* ».
- Étape 2 : « Titres aimés » en tête (« N titres · Playlist automatique »), puis chaque
  playlist du compte avec sa pochette, son nombre de titres et sa visibilité
  (« 42 titres · Privée »).
- Étape 3 : les titres aimés de musique, du plus récent au plus ancien, sans la vidéo hors
  musique ; la lecture commence au titre touché, les suivants sont dans la file.
- Étape 4 : le titre est ajouté à la fin de la file, confirmé par un message.
- Étape 5 : le bouton est désactivé pendant la synchronisation, puis la date se met à jour ;
  chaque changement d'état est annoncé.

Critères d'accessibilité : onglets et titres atteignables au clavier dans l'ordre, chaque
playlist lue d'un seul tenant (titre, nombre, visibilité), bouton de synchronisation nommé.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-006 — Bibliothèque sans réseau

Priorité : critique | Plateformes : Android, iOS, Windows, macOS, Linux (web : en mémoire le temps de la session) | Test auto : app/test/features/library/presentation/library_page_test.dart, app/test/features/library/infrastructure/drift_kept_library_test.dart, app/test/features/library/infrastructure/http_library_repository_test.dart

Préconditions : utilisateur connecté, bibliothèque synchronisée une fois (REC-LIBRARY-005).

Étapes :

1. Fermer l'app, passer en mode avion, relancer l'app et ouvrir la bibliothèque.
2. Toucher « Synchroniser la bibliothèque ».
3. Se connecter à un autre compte sans réseau jamais synchronisé sur cet appareil (ou
   effacer les données de l'espace), en mode avion, et ouvrir la bibliothèque.
4. Quitter le mode avion et toucher « Réessayer ».

Résultat attendu :

- Étape 1 : la bibliothèque s'affiche aussitôt, telle qu'à la dernière synchronisation ;
  « Hors connexion. Bibliothèque du *date* à *heure*. » est affiché et annoncé.
- Étape 2 : même message, rien n'est effacé.
- Étape 3 : « Hors connexion. Votre bibliothèque apparaîtra au retour du réseau. » avec
  « Réessayer » ; la bibliothèque du premier compte n'est jamais visible.
- Étape 4 : la bibliothèque du compte s'affiche.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-007 — Ouvrir et écouter une playlist

Priorité : critique | Plateformes : toutes | Test auto : app/test/features/library/presentation/playlist_page_test.dart, app/test/core/routing/playlist_route_test.dart, server/tests/api/test_playlist_route.py, server/tests/infrastructure/test_youtube_playlists.py

Préconditions : utilisateur connecté dont le compte a une playlist d'au moins 3 titres, dont
une vidéo supprimée ; réseau disponible ; lecteur d'écran actif pour l'étape 5.

Étapes :

1. Ouvrir la bibliothèque et toucher la playlist.
2. Toucher « Lire ».
3. Revenir à la playlist, toucher « Aléatoire », puis « Lire ». Relancer l'app, rouvrir la
   playlist, puis une autre.
4. Toucher le deuxième titre.
5. Avec le lecteur d'écran, parcourir la page.

Résultat attendu :

- Étape 1 : la page s'ouvre : pochette, titre, « *n* titres · *visibilité* », « Lire »,
  « Aléatoire », puis les titres dans l'ordre de la playlist ; la vidéo supprimée n'y est
  pas. « Synchronisée le *date* à *heure* » est affiché et annoncé.
- Étape 2 : le premier titre se lance ; la file contient tous les titres de la playlist.
- Étape 3 : rien ne se lance ; le bouton devient plein et est annoncé « activé ». « Lire » lance
  alors un titre au hasard, aléatoire du lecteur activé. Après une relance de l'app, le bouton est
  toujours activé pour cette playlist, et pas pour les autres ; le toucher de nouveau rend
  « Lire » à l'ordre de la playlist.
- Étape 4 : le deuxième titre se lance ; la file reprend la playlist dans son ordre.
- Étape 5 : le titre de la playlist est annoncé comme titre de page ; chaque bouton est
  nommé ; le menu « ⋮ » d'un titre propose « Lire ensuite » et « Ajouter à la file ».

Critères d'accessibilité : boutons et titres atteignables au clavier dans l'ordre, cibles
de 48 dp, texte lisible à 200 % sans débordement.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-008 — Playlist sans réseau, puis supprimée

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux (web : en mémoire le temps de la session) | Test auto : app/test/features/library/presentation/playlist_page_test.dart, app/test/features/library/infrastructure/drift_kept_playlists_test.dart, app/test/features/library/infrastructure/http_playlist_repository_test.dart, app/test/features/library/infrastructure/drift_kept_library_test.dart

Préconditions : playlist ouverte une fois (REC-LIBRARY-007) et une autre jamais ouverte sur
cet appareil.

Étapes :

1. Fermer l'app, passer en mode avion, relancer l'app, ouvrir la playlist déjà ouverte, puis
   toucher son bouton de synchronisation.
2. Toucher « Lire ».
3. Toujours en mode avion, ouvrir la playlist jamais ouverte.
4. Quitter le mode avion, supprimer la première playlist sur music.youtube.com, puis
   rouvrir la page de cette playlist depuis l'historique de navigation de l'app et la
   synchroniser.
5. Revenir à la bibliothèque et la synchroniser.

Résultat attendu :

- Étape 1 : la playlist s'affiche aussitôt ; une fois le bouton touché, « Hors connexion. Playlist du *date* à
  *heure*. » est affiché et annoncé.
- Étape 2 : la lecture se lance si les titres sont disponibles hors-ligne ; sinon le
  lecteur l'annonce clairement, sans planter.
- Étape 3 : « Hors connexion. Cette playlist apparaîtra au retour du réseau. » avec
  « Réessayer ».
- Étape 4 : « Cette playlist n'existe plus. », sans « Réessayer ».
- Étape 5 : la playlist n'est plus dans la bibliothèque ; ses titres ne sont plus gardés
  sur l'appareil.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-009 — Aimer un titre, puis ne plus l'aimer

Priorité : critique | Plateformes : toutes | Test auto : app/test/core/routing/player_like_test.dart, app/test/features/library/presentation/library_page_test.dart, server/tests/api/test_rating_routes.py, server/tests/infrastructure/test_youtube_ratings.py

Préconditions : utilisateur connecté ; réseau disponible ; un titre non aimé en cours de
lecture ; lecteur d'écran actif pour l'étape 2.

Étapes :

1. Ouvrir le lecteur plein écran et toucher « J'aime ».
2. Passer sur le bouton avec le lecteur d'écran.
3. Ouvrir la bibliothèque, puis la playlist « Titres aimés ».
4. Ouvrir music.youtube.com, rubrique des titres aimés.
5. Dans l'app, ouvrir le menu du titre et choisir « Retirer des titres aimés ».

Résultat attendu :

- Étape 1 : le cœur se remplit aussitôt.
- Étape 2 : « J'aime », annoncé sélectionné.
- Étape 3 : le titre est en tête des titres aimés.
- Étape 4 : le titre y figure.
- Étape 5 : le titre disparaît aussitôt de la liste ; il n'est plus aimé sur
  music.youtube.com après actualisation.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-010 — Aimer un titre sans réseau

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux (web : en mémoire le temps de la session) | Test auto : app/test/core/domain/outbox_replay_test.dart, app/test/core/infrastructure/outbox/drift_outbox_test.dart, app/test/features/library/infrastructure/http_library_repository_test.dart

Préconditions : bibliothèque synchronisée une fois ; un titre non aimé dans la file.

Étapes :

1. Passer en mode avion, ouvrir le lecteur plein écran et toucher « J'aime ».
2. Fermer l'app, la relancer, toujours en mode avion, et ouvrir les titres aimés.
3. Quitter le mode avion et ouvrir la bibliothèque.
4. Ouvrir music.youtube.com, rubrique des titres aimés.

Résultat attendu :

- Étape 1 : le cœur se remplit aussitôt, sans message d'erreur.
- Étape 2 : le titre est en tête des titres aimés.
- Étape 3 : la synchronisation aboutit et le titre reste en tête.
- Étape 4 : le titre y figure.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-011 — Créer une playlist depuis la bibliothèque

Priorité : haute | Plateformes : toutes | Test auto : app/test/features/library/presentation/library_playlist_creation_test.dart, app/test/features/library/presentation/playlist_form_test.dart, app/test/features/library/presentation/playlist_image_crop_test.dart, app/test/core/ui/components/form_dialog_test.dart, app/test/features/library/infrastructure/http_playlist_creation_sender_test.dart, server/tests/api/test_playlist_write_routes.py

Préconditions : connecté, bibliothèque synchronisée, une photo en paysage sur l'appareil.

Étapes :

1. Sur un écran large, ouvrir la bibliothèque ; sur un téléphone, la même page.
2. Toucher « Créer une playlist » (ou « + »), puis toucher ou cliquer en dehors de la
   boîte de dialogue.
3. La rouvrir, saisir le nom « Recette 011 » et une description ; ouvrir la liste
   « Visibilité » et choisir « Non répertoriée ».
4. Toucher le crayon sur l'aperçu de l'image et choisir une photo en paysage ; la
   déplacer, zoomer, puis « Utiliser cette image ».
5. Toucher la poubelle, puis rechoisir la photo et la recadrer.
6. « Créer la playlist », avec le lecteur d'écran actif.
7. Ouvrir music.youtube.com, rubrique des playlists, puis synchroniser la bibliothèque.

Résultat attendu :

- Étape 1 : « Créer une playlist » est écrit en toutes lettres sur l'écran large ; le
  téléphone montre « + », annoncé « Créer une playlist ».
- Étape 2 : la boîte de dialogue se ferme, rien n'est créé.
- Étape 3 : la liste ne propose que Publique, Non répertoriée et Privée ; sous elle
  s'affiche « Seules les personnes qui ont son lien peuvent la voir ». Le bouton
  « Créer la playlist » reste visible pendant que les champs défilent.
- Étape 4 : la photo s'affiche dans une zone carrée ; l'aperçu montre ensuite le carré
  choisi, le crayon et la poubelle posés dessus.
- Étape 5 : l'aperçu revient au pictogramme, sans poubelle.
- Étape 6 : la boîte se ferme, « Playlist « Recette 011 » créée… » est annoncé ; la
  playlist apparaît en tête, puis devient ouvrable une fois envoyée.
- Étape 7 : la playlist y figure, non répertoriée, avec sa description. Dans l'app, la
  bibliothèque et la page de la playlist montrent l'image recadrée, même si YouTube ne
  la montre pas ou l'a refusée ; elle reste après une relance de l'app.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-012 — Créer une playlist sans réseau

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux (web : en mémoire le temps de la session) | Test auto : app/test/features/library/infrastructure/outbox_playlist_creations_test.dart, server/tests/application/test_create_playlist.py

Préconditions : connecté, bibliothèque synchronisée.

Étapes :

1. Passer en mode avion, créer la playlist « Recette 012 » avec une photo prise par
   l'appareil.
2. Ouvrir « Modifications à synchroniser ».
3. Fermer l'app, la relancer, toujours en mode avion, et ouvrir la bibliothèque.
4. Quitter le mode avion.
5. Ouvrir music.youtube.com ; télécharger l'image de la playlist et lire ses métadonnées
   (`exiftool`).

Résultat attendu :

- Étape 1 : aucun message d'erreur ; la playlist est en tête, « Pas encore synchronisée ».
- Étape 2 : « Créer la playlist « Recette 012 » » est en attente.
- Étape 3 : la playlist est toujours là, « Pas encore synchronisée ».
- Étape 4 : elle est envoyée une seule fois et devient ouvrable.
- Étape 5 : une seule playlist « Recette 012 » ; son image ne porte ni lieu ni date de
  prise de vue.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-013 — Modifier une playlist

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux, web | Test auto : app/test/features/library/presentation/playlist_actions_test.dart, app/test/features/library/infrastructure/outbox_playlist_edits_test.dart, server/tests/api/test_playlist_write_routes.py

Préconditions : connecté, une playlist du compte avec une description.

Étapes :

1. Ouvrir la playlist, sur un téléphone puis dans une fenêtre large, et choisir « Modifier ».
2. Changer le nom, puis toucher en dehors de la boîte de dialogue.
3. Rouvrir « Modifier », changer le nom, la visibilité et l'image, puis « Enregistrer ».
4. Revenir à la bibliothèque et la synchroniser.
5. Ouvrir la playlist sur music.youtube.com.
6. En mode avion, changer encore le nom, puis ouvrir « Modifications à synchroniser ».
7. Quitter le mode avion.

Résultat attendu :

- Étape 1 : « Modifier », un crayon, est à côté du nom. « Lire », « Aléatoire », « Modifier les
  titres » et « Supprimer » sont côte à côte, en
  pictogrammes sur le téléphone, avec leur texte dans la fenêtre large. Le formulaire est
  rempli avec le nom, la description, la visibilité et l'image
  de la playlist.
- Étape 2 : la boîte se ferme, rien n'a changé.
- Étape 3 : la page montre tout de suite le nouveau nom, la visibilité et l'image ; « Playlist
  « … » enregistrée. » est affiché.
- Étape 4 : la bibliothèque montre les mêmes.
- Étape 5 : le nom et la visibilité ont changé ; la description est intacte.
- Étape 6 : le nom change sur l'appareil ; « Modifier la playlist « … » » est en attente.
- Étape 7 : la modification est envoyée et quitte la liste.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-014 — Supprimer une playlist

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux, web | Test auto : app/test/features/library/presentation/playlist_actions_test.dart, app/test/features/library/infrastructure/http_playlist_edit_sender_test.dart, server/tests/infrastructure/test_youtube_playlist_writer.py

Préconditions : connecté, deux playlists de test dans le compte (à supprimer pour de bon).

Étapes :

1. Ouvrir la première, puis « Supprimer » et « Annuler ».
2. Recommencer et confirmer.
3. En mode avion, supprimer la seconde, puis relancer l'app.
4. Quitter le mode avion, puis synchroniser la bibliothèque.
5. Ouvrir music.youtube.com.

Résultat attendu :

- Étape 1 : la confirmation nomme la playlist et dit que c'est définitif ; rien n'est supprimé.
- Étape 2 : retour à la bibliothèque, sans la playlist ; « Playlist « … » supprimée. » est
  affiché.
- Étape 3 : la playlist a disparu, et reste absente après la relance.
- Étape 4 : elle ne réapparaît pas ; « Modifications à synchroniser » est vide.
- Étape 5 : les deux playlists n'existent plus.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-015 — Ajouter un titre à une playlist

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux, web | Test auto : app/test/features/library/presentation/add_to_playlist_test.dart, app/test/features/library/infrastructure/outbox_playlist_edits_test.dart, server/tests/infrastructure/test_youtube_playlist_tracks.py

Préconditions : connecté, bibliothèque synchronisée, une playlist de test dans le compte.

Étapes :

1. Chercher un titre, ouvrir son menu « ⋮ », « Ajouter à une playlist », puis choisir la
   playlist de test.
2. Ouvrir la playlist de test, puis music.youtube.com.
3. Ajouter encore le même titre à la même playlist.
4. Lire un autre titre, ouvrir le lecteur plein écran et l'ajouter avec son bouton.
5. En mode avion, ajouter un troisième titre depuis la file d'attente, puis ouvrir
   « Modifications à synchroniser ».
6. Quitter le mode avion, puis ouvrir music.youtube.com.
7. Rouvrir le choix de la playlist et toucher en dehors.

Résultat attendu :

- Étape 1 : les playlists du compte sont listées ; « « … » ajouté à « … ». » est affiché.
- Étape 2 : le titre est à la fin de la playlist, des deux côtés.
- Étape 3 : « « … » est déjà dans « … ». » ; il n'y est qu'une fois.
- Étape 4 : le titre est ajouté ; le bouton montre son texte dans une fenêtre large, son
  pictogramme seul sur un téléphone.
- Étape 5 : le titre est dans la playlist sur l'appareil ; « Ajouter « … » à « … » » est en
  attente.
- Étape 6 : le titre y est, une seule fois, et la modification a quitté la liste.
- Étape 7 : la boîte se ferme, rien n'est ajouté.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-016 — Retirer et réordonner les titres d'une playlist

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux, web | Test auto : app/test/features/library/presentation/playlist_arrangement_test.dart, app/test/features/library/infrastructure/outbox_playlist_arrangement_test.dart, server/tests/infrastructure/test_youtube_playlist_tracks.py

Préconditions : connecté, une playlist de test d'au moins quatre titres dans le compte, triée à
la main.

Étapes :

1. Ouvrir la playlist de test, puis le menu « ⋮ » du troisième titre et « Monter ».
2. Ouvrir « Modifier les titres », glisser le premier titre à la fin par sa poignée, puis
   « Valider ».
3. Ouvrir le menu d'un titre, puis « Retirer de la playlist ».
4. Ouvrir music.youtube.com.
5. En mode avion, déplacer un titre et en retirer un autre, puis ouvrir « Modifications à
   synchroniser ».
6. Quitter le mode avion, puis ouvrir music.youtube.com.
7. Sur music.youtube.com, ajouter à la playlist un titre qu'elle a déjà, puis la synchroniser
   dans l'app avec son bouton.
8. Déplacer la première copie, puis la retirer.
9. Avec un lecteur d'écran, monter un titre par son menu.

Résultat attendu :

- Étape 1 : le titre est à la deuxième place.
- Étape 2 : le titre reste où il est lâché, sans revenir en arrière.
- Étape 3 : « « … » retiré de « … ». » est affiché ; le nombre de titres baisse d'un.
- Étape 4 : mêmes titres, dans le même ordre.
- Étape 5 : les changements sont montrés ; « Déplacer « … » dans « … » » et « Retirer « … » de
  « … » » sont en attente.
- Étape 6 : mêmes titres, dans le même ordre ; les modifications ont quitté la liste.
- Étape 7 : les deux copies sont montrées.
- Étape 8 : seule la copie choisie se déplace, puis disparaît ; l'autre reste à sa place, aussi
  sur music.youtube.com.
- Étape 9 : « « … » est maintenant le numéro … sur … » est annoncé.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-017 — Rouvrir une playlist dans la journée

Priorité : moyenne | Plateformes : toutes (web : le temps de la session) | Test auto : app/test/features/library/presentation/playlist_page_test.dart, app/test/features/library/domain/playlist_details_test.dart, app/test/features/library/infrastructure/refreshing_edit_sender_test.dart

Préconditions : connecté, une playlist de test dans le compte.

Étapes :

1. Ouvrir la playlist de test, revenir à la bibliothèque, puis la rouvrir.
2. Sur music.youtube.com, ajouter un titre à cette playlist, puis la rouvrir dans l'app.
3. Toucher le bouton de synchronisation, ou tirer la liste vers le bas.
4. Sur music.youtube.com, ajouter un autre titre ; attendre une minute, puis déplacer un titre
   dans l'app.
5. Rouvrir la playlist plus de 24 heures après.

Résultat attendu :

- Étape 1 : la playlist s'affiche tout de suite, sans « Synchronisation de la playlist… », avec
  la date de la dernière synchronisation.
- Étape 2 : le nouveau titre n'est pas encore montré.
- Étape 3 : le nouveau titre apparaît et la date change.
- Étape 4 : le titre déplacé est tout de suite à sa place ; l'autre titre ajouté apparaît peu
  après.
- Étape 5 : la playlist se synchronise à l'ouverture.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-018 — Modifier plusieurs titres d'une playlist à la fois

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux, web | Test auto : app/test/features/library/presentation/playlist_editor_test.dart, app/test/features/library/presentation/playlist_drag_group_test.dart, app/test/features/library/presentation/playlist_selection_test.dart, app/test/features/library/domain/playlist_rearrangement_test.dart, app/test/features/library/infrastructure/outbox_playlist_arrangement_test.dart

Préconditions : connecté, une playlist de test d'au moins six titres et deux autres playlists
dans le compte.

Étapes :

1. Ouvrir la playlist de test, puis « Modifier les titres ».
2. Cocher deux titres, puis glisser l'un d'eux plus bas par sa poignée.
3. Toucher la corbeille d'un autre titre, puis « Retirer ».
4. Toucher « Annuler ».
5. Refaire les étapes 1 à 3, puis « Valider ». Ouvrir music.youtube.com.
6. Rouvrir le mode édition, cocher deux titres et, par le menu de la barre, « Tout aimer », puis
   « Ajouter à des playlists » : en cocher deux, puis « Ajouter ».
7. Déplacer un titre, puis revenir en arrière.
8. Sur ordinateur, au clavier : aller sur un titre, Ctrl + flèche bas deux fois, puis Alt +
   flèche bas.
9. Avec un lecteur d'écran, parcourir une ligne et la barre.

Résultat attendu :

- Étape 1 : cases, corbeilles et poignées apparaissent ; la barre du bas dit « Aucun titre
  sélectionné » et « Supprimer la sélection » est désactivé.
- Étape 2 : pendant le glissement, les deux titres suivent le doigt avec le nombre « 2 » ; une
  fois lâchés, ils se suivent à la nouvelle place.
- Étape 3 : une confirmation est demandée ; le titre disparaît.
- Étape 4 : la playlist est comme au départ.
- Étape 5 : « Playlist « … » enregistrée. » ; mêmes titres, dans le même ordre, sur
  music.youtube.com.
- Étape 6 : la barre dit « Titres aimés. », puis « Ajoutés à …, …. » ; la playlist ouverte n'est
  pas proposée.
- Étape 7 : « Abandonner vos changements ? » est demandé ; la page reste ouverte.
- Étape 8 : trois titres sont sélectionnés, puis descendent ensemble.
- Étape 9 : le titre et l'état de sa case sont lus d'un seul tenant ; le nombre de titres
  sélectionnés est annoncé quand il change.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-019 — Enregistrer un album et un artiste

Priorité : haute | Plateformes : toutes (web : en mémoire le temps de la session) | Test auto : app/test/features/search/presentation/save_catalog_page_test.dart, app/test/features/library/presentation/library_saved_list_test.dart, app/test/features/library/infrastructure/drift_saved_items_test.dart

Préconditions : utilisateur connecté, bibliothèque synchronisée une fois ; lecteur d'écran actif
pour l'étape 2 ; un téléphone, puis une fenêtre large.

Étapes :

1. Rechercher « random access memories », ouvrir l'album et toucher « Enregistrer dans la
   bibliothèque », à côté de « Lire ».
2. Avec le lecteur d'écran, se placer sur ce bouton.
3. Ouvrir la page de Daft Punk et toucher « Enregistrer dans la bibliothèque », à côté du nom.
4. Ouvrir la bibliothèque, onglet « Albums », puis onglet « Artistes ».
5. Toucher l'album, revenir, puis dans son menu « ⋮ » choisir « Retirer de la bibliothèque ».

Résultat attendu :

- Étape 1 : le bouton devient aussitôt « Retirer de la bibliothèque », coché ; il montre son
  texte dans la fenêtre large, son pictogramme seul sur le téléphone, comme « Lire ».
- Étape 2 : « Retirer de la bibliothèque, bouton ».
- Étape 4 : l'album, avec sa pochette et « Daft Punk » ; l'artiste, avec sa photo ronde ; le
  dernier enregistré en tête.
- Étape 5 : la page de l'album s'ouvre ; une fois retiré, il disparaît de l'onglet et sa
  page propose à nouveau « Enregistrer dans la bibliothèque ».

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-020 — Albums et artistes enregistrés sans réseau, propres au compte

Priorité : moyenne | Plateformes : Android, iOS, Windows, macOS, Linux | Test auto : app/test/features/library/infrastructure/drift_saved_items_test.dart, app/test/core/infrastructure/database/space_database_migration_test.dart

Préconditions : un album enregistré avec le compte A ; un compte B connu de l'appareil.

Étapes :

1. Passer en mode avion, ouvrir une page artiste déjà vue et l'enregistrer.
2. Fermer l'app, la relancer en mode avion et ouvrir l'onglet « Artistes ».
3. Changer pour le compte B et ouvrir les onglets « Albums » et « Artistes ».

Résultat attendu :

- Étape 1 : l'artiste est enregistré, sans message d'erreur.
- Étape 2 : il y figure.
- Étape 3 : aucun album ni artiste du compte A.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-021 — Filtrer la bibliothèque

Priorité : moyenne | Plateformes : toutes | Test auto : app/test/features/library/presentation/library_arrangement_page_test.dart, app/test/features/library/domain/library_arrangement_test.dart

Préconditions : bibliothèque synchronisée avec plusieurs playlists et titres aimés ; un album
enregistré.

Étapes :

1. Dans « Filtrer la bibliothèque », taper le nom d'une playlist en majuscules et sans ses
   accents.
2. Taper « aimés ».
3. Ouvrir « Albums » avec un texte qui ne correspond à aucun album.
4. Toucher « Effacer le texte ».

Résultat attendu :

- Étape 1 : seule cette playlist reste dans « Playlists », sans « Titres aimés ».
- Étape 2 : seule la playlist « Titres aimés » reste.
- Étape 3 : « Rien ne correspond à « … ». », sans erreur.
- Étape 4 : tous les éléments reviennent, dans chaque onglet.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-022 — Trier chaque onglet de la bibliothèque

Priorité : moyenne | Plateformes : toutes | Test auto : app/test/features/library/presentation/library_arrangement_page_test.dart, app/test/features/library/domain/library_arrangement_test.dart

Préconditions : deux albums enregistrés, le plus récent n'étant pas le premier de A à Z.

Étapes :

1. Ouvrir « Albums », toucher « Trier : Plus récents » et choisir « Titre, de A à Z ».
2. Choisir « Artiste, de A à Z ».
3. Ouvrir « Playlists » et toucher le bouton de tri.
4. Avec TalkBack ou VoiceOver, se placer sur le bouton de tri.

Résultat attendu :

- Étape 1 : les albums sont rangés par titre, sans tenir compte des majuscules ni des accents.
- Étape 2 : ils sont rangés par artiste.
- Étape 3 : « Plus récents » est coché ; « Artiste, de A à Z » n'est pas proposé.
- Étape 4 : le lecteur d'écran annonce « Trier : » et l'ordre en cours.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-023 — Ouvrir l'album et l'artiste d'un titre aimé ou d'une playlist

Priorité : moyenne | Plateformes : toutes | Test auto : app/test/features/library/presentation/library_liked_links_test.dart, app/test/features/library/presentation/playlist_track_links_test.dart, app/test/features/library/infrastructure/account_track_rows_test.dart, app/test/core/routing/catalog_links_test.dart, server/tests/application/test_credit_tracks.py, server/tests/application/test_kept_lookup.py, server/tests/infrastructure/test_ytmusic_portraits.py, server/tests/infrastructure/test_ytmusic_credits.py

Préconditions : un titre audio aimé (pas un clip), un titre aimé à plusieurs artistes (ex.
« Get Lucky »), un clip aimé, une playlist du compte contenant le titre audio.

Étapes :

1. Synchroniser la bibliothèque deux fois, à quelques secondes d'écart.
2. Dans la playlist « Titres aimés », ouvrir le menu « ⋮ » du titre audio et toucher « Voir l'album ».
3. Revenir, rouvrir le menu et toucher « Voir l'artiste » ; revenir et toucher le nom de
   l'artiste sous le titre.
4. Ouvrir le menu du titre à plusieurs artistes, toucher « Voir les artistes », puis l'un
   d'eux ; revenir, rouvrir la fenêtre et toucher « Fermer ».
5. Ouvrir le menu du clip.
6. Ouvrir la playlist, puis le menu du titre audio.
7. Passer en mode avion, relancer l'app, rouvrir le menu du titre audio puis la fenêtre
   « Voir les artistes » du titre à plusieurs artistes.

Résultat attendu :

- Étape 2 : la page de l'album s'ouvre.
- Étape 3 : la page de l'artiste s'ouvre, dans les deux cas.
- Étape 4 : une seule entrée « Voir les artistes » ; la fenêtre « Artistes » liste chaque
  artiste qui a une page, avec sa photo ronde (ou un pictogramme) et son nom ; toucher une
  ligne ouvre sa page ; « Fermer » ferme la fenêtre sans rien ouvrir. Le lecteur d'écran
  annonce chaque nom.
- Étape 5 : « Voir l'artiste » est proposé, pas « Voir l'album ».
- Étape 6 : « Voir l'album » et « Voir l'artiste » sont proposés.
- Étape 7 : les entrées et la fenêtre sont toujours là, photos comprises si elles ont déjà
  été affichées ; une page jamais ouverte affiche le message hors connexion, sans plantage.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-024 — La playlist automatique des titres aimés

Priorité : haute | Plateformes : toutes | Test auto : app/test/features/library/presentation/liked_page_test.dart, app/test/core/routing/liked_route_test.dart

Préconditions : connecté ; bibliothèque synchronisée avec au moins trois titres aimés et une
playlist du compte ; lecteur d'écran actif pour l'étape 6.

Étapes :

1. Ouvrir la bibliothèque, onglet « Playlists ».
2. Toucher « Titres aimés ».
3. Toucher « Aléatoire », puis « Lire ».
4. Toucher « Télécharger ».
5. Ouvrir le menu « ⋮ » d'un titre, choisir « Ajouter à une playlist » et une playlist.
6. Parcourir la page avec le lecteur d'écran.

Résultat attendu :

- Étape 1 : « Titres aimés » en tête, avec un cœur, « N titres · Playlist automatique » ;
  l'onglet « Titres aimés » n'existe plus.
- Étape 2 : en-tête « Titres aimés », « Lire », « Aléatoire » et « Télécharger » ; ni
  « Modifier », ni « Modifier les titres », ni « Supprimer ». Le menu d'un titre propose
  « Retirer des titres aimés » mais ni « Monter », ni « Descendre », ni « Retirer de la
  playlist ».
- Étape 3 : tous les titres aimés sont dans la file, en aléatoire.
- Étape 4 : les titres se téléchargent, avec l'avancement ; ils se lisent hors connexion.
- Étape 5 : le titre rejoint la playlist choisie et reste dans les titres aimés.
- Étape 6 : chaque action est nommée ; la ligne de la playlist se lit d'un seul tenant.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-LIBRARY-025 — Naviguer sur un écran large

Priorité : haute | Plateformes : Windows, macOS, Linux, web, tablette couchée | Test auto :
app/test/core/routing/side_navigation_route_test.dart,
app/test/core/routing/wide_pages_route_test.dart, app/test/core/ui/components/split_page_test.dart

Préconditions : utilisateur connecté, au moins deux playlists et un titre aimé ; fenêtre d'au
moins 1100 × 700.

Étapes :

1. Ouvrir l'accueil.
2. Dans la barre de gauche, choisir une playlist, puis une autre, puis « Paramètres ». Toucher
   « Retour ».
3. Ouvrir une playlist ; faire défiler ses titres.
4. Toucher « Modifier les titres », choisir un titre, ouvrir « Paramètres » dans la barre, puis
   « Retour ».
5. Toucher « Créer une playlist » dans la barre et la créer.
6. Ouvrir « Titres aimés », un album, un artiste et la bibliothèque.
7. Rétrécir la fenêtre jusqu'à la largeur d'un téléphone.
8. Parcourir la barre au clavier, puis avec un lecteur d'écran ; agrandir le texte à 200 %.

Résultat attendu :

- Étape 1 : à gauche, Accueil, Rechercher, Bibliothèque, Paramètres, « Créer une playlist », puis
  « Titres aimés » et les playlists. L'accueil ne répète pas ces boutons.
- Étape 2 : la page change à côté de la barre, qui montre la page affichée ; « Retour » ramène à
  l'accueil, sans repasser par chaque playlist.
- Étape 3 : pochette, titre et actions restent à gauche ; les actions sont des boutons ronds sans
  texte, « Lire » plus grand au milieu, chacun nommé au survol ; seuls les titres défilent, leur durée au
  bout de la ligne.
- Étape 4 : les modifications en cours sont toujours là.
- Étape 5 : la playlist apparaît dans la barre.
- Étape 6 : les pages occupent la largeur ; la bibliothèque range ses lignes sur plusieurs
  colonnes.
- Étape 7 : la barre disparaît, l'accueil retrouve ses boutons et l'en-tête repasse au-dessus des
  titres.
- Étape 8 : chaque ligne est atteinte et nommée, la page affichée est annoncée « sélectionnée » ;
  rien ne déborde, la barre défile.

Statut : ☐ OK ☐ KO — Version / date / testeur
