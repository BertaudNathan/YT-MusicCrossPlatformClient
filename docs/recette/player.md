# Cahier de recette — Lecture

Scénarios de US-PLAYER-01 à 06, 09 et 10, et US-QUEUE-06 ([cahier des charges](../cahier-des-charges.md),
[ADR 0011](../adr/0011-lecture-relayee-par-le-serveur.md)). Format : [tests.md](../conventions/tests.md).

## REC-PLAYER-001 — Lancer la lecture d'un titre depuis la recherche

Priorité : critique | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/search/presentation/search_page_test.dart, app/test/features/player/ (tests widget ; E2E `integration_test/player/rec_player_001_test.dart` à venir)

Préconditions : utilisateur connecté, réseau disponible, lecteur d'écran actif.

Étapes :

1. Rechercher « daft punk ».
2. Toucher le titre « Instant Crush ».
3. Revenir à l'accueil.

Résultat attendu :

- Étape 2 : le mini-lecteur apparaît sous la page avec la pochette, le titre et les
  artistes ; un indicateur « Chargement du titre », puis la musique en moins de 10 secondes
  (le serveur attend que YouTube serve le flux, ADR 0011) ; le lecteur d'écran annonce
  « Lecture de Instant Crush ». La position avance.
- La file contient les titres et clips des résultats, à partir de celui touché ; les albums,
  artistes et playlists ne lancent rien pour l'instant.
- Étape 3 : le mini-lecteur reste visible et la lecture continue.

Critères d'accessibilité : chaque bouton du lecteur fait au moins 48 dp et porte un libellé
(« Titre précédent », « Mettre en pause », « Titre suivant ») ; la barre de position est lue
« Position dans le titre, 1:05 sur 5:38 » et se règle au clavier (flèches).

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-002 — Contrôler la lecture

Priorité : critique | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/player/

Préconditions : un titre de la recherche en lecture, au moins deux titres dans la file.

Étapes :

1. Mettre en pause, puis reprendre.
2. Déplacer la barre de position au milieu du titre.
3. Après 15 secondes de lecture, « Titre suivant » ; puis trois fois « Titre suivant » en
   moins de 2 secondes.
4. Après plus de 3 secondes, « Titre précédent » ; puis de nouveau dans les 3 premières
   secondes.
5. Laisser le dernier titre de la file aller au bout ; déplacer la barre de position, puis
   « Lire ».

Résultat attendu :

- Étape 1 : le son s'arrête et reprend au même endroit ; le bouton devient « Lire » puis
  « Mettre en pause ».
- Étape 2 : la lecture reprend à la position choisie, en moins d'une seconde.
- Étape 3 : le titre suivant démarre et est annoncé en moins de 2 secondes (préparé
  d'avance) ; après les appuis rapides, le titre atteint démarre sans message d'erreur ;
  « Titre suivant » est désactivé au dernier titre.
- Étape 4 : le premier appui revient au début du titre, le second au titre précédent.
- Étape 5 : la lecture s'arrête, le mini-lecteur reste sur le dernier titre, revenu à son
  début ; déplacer la barre ne relance pas le son ; « Lire » reprend à l'endroit choisi.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-003 — Titre illisible, réseau perdu, web

Priorité : haute | Plateformes : toutes | Test auto : app/test/features/player/

Préconditions : utilisateur connecté.

Étapes :

1. Lancer un titre retiré de YouTube (ou bloqué dans le pays).
2. Lancer un titre, puis passer en mode avion avant le suivant.
3. Sur le web, toucher un titre de la recherche.
4. Se déconnecter pendant la lecture.

Résultat attendu :

- Étape 1 : « Ce titre ne peut pas être lu. » s'affiche et est lu par le lecteur d'écran ;
  le titre suivant démarre. Aucun plantage.
- Étape 2 : « Vous êtes hors connexion. Ce titre nécessite une connexion. », une seule fois,
  puis le prochain titre téléchargé, ou l'arrêt s'il n'y en a pas (`REC-OFFLINE-003`).
- Étape 3 : « La lecture est disponible dans l'app installée. », une seule fois.
- Étape 4 : la musique s'arrête et le mini-lecteur disparaît ; un autre compte ne retrouve
  pas la file.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-004 — Lecture en arrière-plan et contrôles du système

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux | Test auto :
app/test/features/player/ (lien et adaptateur), app/test/android/, app/test/ios/

Préconditions : utilisateur connecté, un titre de la recherche en lecture, au moins deux
titres dans la file.

Étapes :

1. Mobile : verrouiller l'écran pendant 2 minutes, puis regarder l'écran verrouillé.
2. Mobile : depuis l'écran verrouillé ou la notification, mettre en pause, reprendre, passer
   au titre suivant, puis déplacer la barre de position.
3. Mobile : revenir à l'accueil du système et ouvrir une autre app pendant la lecture.
4. Desktop : avec la fenêtre de l'app réduite, utiliser les touches média du clavier
   (lecture/pause, suivant, précédent) ; ouvrir la fenêtre média du système (Windows : le
   volume ; macOS : le centre de contrôle).
5. Se déconnecter pendant la lecture.

Résultat attendu :

- Étape 1 : la musique ne s'est pas arrêtée ; l'écran verrouillé montre le titre, l'artiste
  et la pochette.
- Étape 2 : chaque commande agit sur l'app comme son bouton du mini-lecteur ; le
  mini-lecteur suit à la réouverture ; « Titre suivant » est absent au dernier titre.
  Android 13+ : pochette en fond, barre de position entre précédent et suivant, puis
  « J'aime » (sans effet pour l'instant) et « Lecture aléatoire », qui change d'icône et
  mélange la file.
- Étape 3 : la lecture continue ; la notification montre le titre et ses boutons, dans la
  langue de l'appareil.
- Étape 4 : les touches agissent sur l'app ; la fenêtre média montre le titre et l'artiste.
- Étape 5 : la musique s'arrête, la notification et les contrôles du système disparaissent.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-005 — Lecteur plein écran

Priorité : haute | Plateformes : toutes (lecture : hors web) | Test auto :
app/test/core/ui/components/full_player_test.dart, app/test/core/routing/player_route_test.dart

Préconditions : utilisateur connecté, un titre de la recherche en lecture, au moins deux
titres dans la file.

Étapes :

1. Toucher la pochette ou le titre dans le mini-lecteur.
2. Mettre en pause, passer au titre suivant, déplacer la barre de position, activer
   l'aléatoire et la répétition.
3. Toucher « File d'attente » ; y toucher un titre. « Réduire le lecteur », rouvrir le
   lecteur ; fermer l'app, la relancer et rouvrir le lecteur. Toucher de nouveau « File
   d'attente ».
4. Sur téléphone, tourner l'écran ; sur ordinateur, agrandir la fenêtre ; agrandir le texte du système à 200 %.
5. Avec un lecteur d'écran, parcourir le mini-lecteur puis le plein écran.

Résultat attendu :

- Étape 1 : le lecteur plein écran s'ouvre et remplace le mini-lecteur : grande pochette,
  titre, artistes, barre de position, puis aléatoire, précédent, lecture, suivant et
  répétition, plus grands que dans le mini-lecteur.
- Étape 2 : chaque commande agit comme dans le mini-lecteur ; l'écran suit la lecture.
- Étape 3 : la file se déplie à côté du lecteur, à droite, sur grand écran, et sous le
  lecteur sur téléphone, où la pochette se réduit : titre, position et toutes les commandes
  restent visibles au-dessus d'elle, sans quitter le lecteur ; le titre touché se lance. « Réduire le lecteur »
  ramène à la page d'où on venait, avec le mini-lecteur. Le lecteur se rouvre avec la file
  dépliée, y compris après la relance. Le second appui la replie, et le lecteur se rouvre
  ensuite sans elle. Le bouton est annoncé « sélectionné » quand la file est dépliée.
- Étape 4 : en paysage, grande pochette, barre de position sur toute la largeur, titre à gauche
  des commandes. Tout reste lisible et atteignable, en défilant si besoin ; rien ne déborde. Animations
  réduites dans le système : la file apparaît sans glisser.
- Étape 5 : la zone du titre du mini-lecteur est annoncée « Ouvrir le lecteur, bouton » avec
  le titre et l'artiste ; chaque bouton du plein écran a son nom.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-006 — Piloter la lecture au clavier

Priorité : haute | Plateformes : Windows, macOS, Linux, web | Test auto : app/test/features/player/presentation/player_shortcuts_test.dart, app/test/core/routing/player_route_test.dart

Préconditions : utilisateur connecté, un titre en lecture, au moins deux titres dans la file,
pas de souris.

Étapes :

1. Sur l'accueil, appuyer sur Espace, puis de nouveau sur Espace.
2. Appuyer sur Flèche droite, puis sur Flèche gauche.
3. Appuyer sur Ctrl + Flèche droite (Cmd sur macOS), puis sur Ctrl + Flèche gauche.
4. Ouvrir la recherche, taper « daft punk » dans le champ, déplacer le curseur avec les
   flèches.
5. Avec Tab, placer le focus sur « File d'attente » du mini-lecteur, appuyer sur Espace.
6. Ouvrir le lecteur plein écran et refaire les étapes 1 à 3.

Résultat attendu :

- Étape 1 : la lecture se met en pause puis reprend ; le bouton du mini-lecteur suit.
- Étape 2 : la position avance de 5 secondes, puis recule de 5 secondes, sans sortir du
  titre.
- Étape 3 : le titre suivant démarre, puis « précédent » agit comme le bouton (début du
  titre passé ses 3 premières secondes, titre précédent sinon).
- Étape 4 : l'espace s'écrit dans le champ et les flèches déplacent le curseur ; la lecture
  n'est pas touchée.
- Étape 5 : la file d'attente s'ouvre ; la lecture n'est pas mise en pause.
- Étape 6 : mêmes résultats dans le plein écran.
- Touches média du clavier : voir REC-PLAYER-004 (elles passent par les contrôles du
  système, même app en arrière-plan).

Critères d'accessibilité : aucun piège au clavier ; Tab parcourt les contrôles dans l'ordre
sans s'arrêter sur un élément invisible ; Espace et Entrée activent toujours le bouton qui a
le focus.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-007 — Reprendre la lecture au relancement

Priorité : moyenne | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/player/application/playback_session_resume_test.dart, app/test/features/player/application/resume_recorder_test.dart, app/test/features/player/infrastructure/resume_store_test.dart, app/test/core/routing/player_route_test.dart

Préconditions : utilisateur connecté, réseau disponible, au moins trois titres dans la file,
aléatoire activé.

Étapes :

1. Lancer le deuxième titre de la file, l'écouter environ 1 min 30, le mettre en pause.
2. Fermer complètement l'app, puis la relancer.
3. Regarder le mini-lecteur, puis ouvrir la file d'attente.
4. Dans le plein écran, déplacer le curseur de position vers 0:30, puis appuyer sur
   « Lecture ».
5. Pendant la lecture, fermer l'app de force (gestionnaire des tâches ou balayage), la
   relancer.
6. Se déconnecter, se connecter avec un autre compte.

Résultat attendu :

- Étape 3 : le mini-lecteur montre le même titre, en pause, à la position où on l'avait
  laissé ; la file a le même ordre, l'aléatoire et la répétition sont dans le même état.
  Aucun son, aucune demande réseau avant l'étape 4.
- Étape 4 : la lecture reprend à 0:30.
- Étape 5 : le titre revient, en pause, au plus 10 secondes avant l'endroit où l'app a été
  fermée.
- Étape 6 : le lecteur de l'autre compte est vide ; la file du premier compte n'apparaît
  jamais.
- Web : rien n'est repris au relancement (pas d'espace local).

Critères d'accessibilité : le lecteur d'écran annonce le titre et l'état « en pause » du
mini-lecteur restauré ; le bouton « Lecture » a le focus clavier attendu.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-008 — Qualité audio en Wi-Fi et en données mobiles

Priorité : moyenne | Plateformes : Android, iOS (données mobiles) ; Windows, macOS, Linux (Wi-Fi ou Ethernet) | Test auto : app/test/features/settings/presentation/audio_quality_section_test.dart, app/test/features/settings/presentation/audio_quality_controller_test.dart, app/test/core/infrastructure/network_kind_test.dart, app/test/features/player/infrastructure/relay_stream_resolver_test.dart, server/tests/api/test_stream_route.py, server/tests/infrastructure/test_ytdlp_stream_resolver.py

Préconditions : utilisateur connecté, téléphone avec Wi-Fi et données mobiles, journal
d'accès du serveur visible, lecteur d'écran actif.

Étapes :

1. Ouvrir Réglages, section « Qualité audio ».
2. Choisir « Haute » en Wi-Fi et « Basse (économise les données) » en données mobiles.
3. En Wi-Fi, lancer un titre.
4. Couper le Wi-Fi (données mobiles seules), passer au titre suivant.
5. Fermer et relancer l'app, rouvrir les réglages.
6. Avec le lecteur d'écran, parcourir la section.

Résultat attendu :

- Étape 1 : « Haute » est cochée en Wi-Fi, « Normale » en données mobiles (valeurs par
  défaut) ; la note « S'applique à partir du titre suivant » est visible.
- Étape 3 : le journal du serveur montre `GET /v1/streams/{videoId}` sans paramètre
  `quality` (meilleur débit).
- Étape 4 : le titre en cours n'a pas été coupé ; le suivant est demandé avec
  `quality=low`, et le son est audiblement plus compressé.
- Étape 5 : les choix de l'étape 2 sont toujours cochés.
- Étape 6 : « Qualité audio », « En Wi-Fi » et « En données mobiles » sont annoncés comme des
  titres ; chaque option annonce son nom et son état coché.

Critères d'accessibilité : cibles ≥ 48 dp, contraste ≥ 4,5:1 en clair, en sombre et en
contraste élevé ; tout se règle au clavier (Tab, flèches, Espace).

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-009 — Gestes du lecteur plein écran

Priorité : moyenne | Plateformes : Android, iOS (écran tactile) ; Windows, macOS, Linux (souris, contrôle) | Test auto : app/test/core/ui/components/swipe_area_test.dart, app/test/core/ui/components/artwork_carousel_test.dart, app/test/core/ui/components/full_player_test.dart, app/test/features/player/presentation/full_player_page_test.dart

Préconditions : utilisateur connecté, un titre en lecture au milieu d'une file d'au moins
trois titres aux pochettes différentes, lecteur plein écran ouvert, file repliée.

Étapes :

1. Faire glisser lentement la pochette vers la gauche, en la suivant des yeux, puis lâcher.
2. Après plus de 3 secondes de lecture, balayer la pochette vers la droite.
3. Faire glisser doucement la pochette de quelques millimètres sur le côté, puis lâcher.
   Toucher ensuite « Titre suivant ».
4. Faire glisser le curseur de la barre de position ; faire défiler la page en la faisant
   glisser sous la pochette (téléphone couché, texte du système à 200 % ou file dépliée).
5. Balayer le lecteur vers le haut, depuis la pochette puis depuis le titre ou un espace vide.
   Fermer le lecteur et le rouvrir.
6. Balayer le lecteur vers le bas, deux fois. Rouvrir la file, tirer sa liste vers le bas.
7. Mettre l'appareil en arabe ; balayer la pochette vers la droite.
8. Sur desktop, faire glisser la pochette à la souris.
9. Avec TalkBack ou VoiceOver, parcourir le lecteur.

Résultat attendu :

- Étape 1 : la pochette suit le doigt et celle du titre suivant entre par la droite ; au
  lâcher, elle se place au centre, sans clignoter, et le titre suivant commence et est
  annoncé.
- Étape 2 : la pochette précédente entre par la gauche et le titre précédent commence (pas
  de retour au début du titre, contrairement au bouton).
- Étape 3 : la pochette revient en place ; le titre ne change pas. Au bouton, le carrousel
  glisse jusqu'à la pochette du titre suivant.
- Étape 4 : la position change et la page défile ; le titre ne change pas.
- Étape 5 : la file se déplie comme avec le bouton, par-dessus le bas du lecteur sur téléphone ;
  les commandes restent visibles ; elle est toujours dépliée
  à la réouverture, et le bouton « File d'attente » est annoncé « sélectionné ».
- Étape 6 : le premier geste replie la file, le second réduit le lecteur et ramène à la page
  d'où on venait, avec le mini-lecteur. Tirer la liste de la file la fait défiler ; déjà en haut,
  la replie.
- Étape 7 : le titre suivant commence (sens inversé).
- Étape 8 : rien ne se passe ; les boutons restent les seules commandes.
- Étape 9 : aucune action de geste n'est proposée ; « Titre suivant », « Titre précédent »,
  « File d'attente » et « Réduire le lecteur » sont annoncés et font la même chose.

Critères d'accessibilité : chaque geste a son bouton (WCAG 2.5.1) ; cibles ≥ 48 dp.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-010 — Gestes du mini-lecteur

Priorité : moyenne | Plateformes : Android, iOS (écran tactile) | Test auto : app/test/core/ui/components/mini_player_test.dart

Préconditions : utilisateur connecté, un titre en lecture au milieu d'une file d'au moins
trois titres, mini-lecteur visible sous une page.

Étapes :

1. Balayer la pochette ou le titre du mini-lecteur vers la gauche, puis vers la droite.
2. Balayer la pochette ou le titre vers le haut.
3. Revenir ; faire glisser le curseur de la barre de position du mini-lecteur.
4. Toucher la pochette ; revenir, toucher le nom de l'artiste.

Résultat attendu :

- Étape 1 : le titre suivant commence, puis le précédent.
- Étape 2 : le lecteur plein écran s'ouvre.
- Étape 3 : seule la position change.
- Étape 4 : le lecteur plein écran s'ouvre les deux fois, jamais la page de l'artiste ni de
  l'album.

Critères d'accessibilité : le lecteur d'écran annonce toujours « Ouvrir le lecteur,
bouton », sans action de geste ; les boutons du mini-lecteur font la même chose.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-011 — Cache audio d'un serveur privé

Priorité : basse | Plateformes : serveur, avec n'importe quelle app installée | Test auto : server/tests/api/test_stream_cache.py, server/tests/infrastructure/test_file_audio_cache.py, server/tests/infrastructure/test_audio_cache_settings.py

Préconditions : serveur lancé avec `YTM_AUDIO_CACHE_MAX_GB=1` et un `YTM_AUDIO_CACHE_DIR`
vide ; app connectée à ce serveur.

Étapes :

1. Écouter un titre jusqu'à sa fin.
2. Fermer l'app, redémarrer le serveur, puis relire ce titre et s'y déplacer.
3. Lancer un autre titre et le passer au bout de quelques secondes.
4. Modifier le fichier du premier titre avec un éditeur, redémarrer le serveur, relire le titre.
5. Régler `YTM_AUDIO_CACHE_MAX_GB=0`, redémarrer le serveur, relire le titre.

Résultat attendu :

- Étape 1 : un fichier `.audio` apparaît dans le dossier.
- Étape 2 : le titre démarre en moins de 2 s ; le déplacement est immédiat.
- Étape 3 : aucun fichier de ce titre ne reste, sauf si l'app l'avait déjà reçu en entier.
- Étape 4 : le titre se lit normalement, avec l'attente habituelle ; son fichier est refait.
- Étape 5 : le titre se lit avec l'attente habituelle ; le dossier ne change pas.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-PLAYER-012 — YouTube bloque le serveur

Priorité : haute | Plateformes : toutes les apps installées | Test auto : server/tests/infrastructure/test_pausing_stream_resolver.py, app/test/features/player/application/playback_session_offline_test.dart, app/test/features/downloads/application/download_manager_test.dart

Préconditions : app connectée à un serveur que YouTube bloque (réponse 503 `youtube_blocked`) ;
une playlist dont aucun titre n'est téléchargé, une autre dont seul le cinquième l'est.

Étapes :

1. Lancer la première playlist.
2. Lancer la deuxième playlist depuis son premier titre.
3. Télécharger un titre.
4. Attendre la fin du blocage et de la pause du serveur, puis relancer la première playlist.

Résultat attendu :

- Étape 1 : « YouTube limite les demandes pour le moment. Réessayez plus tard. » s'affiche une
  fois ; la lecture s'arrête sur le premier titre, sans parcourir la playlist.
- Étape 2 : le même message, puis le cinquième titre se lit.
- Étape 3 : le titre reste en attente, sans passer en échec, et se télécharge plus tard.
- Étape 4 : le titre se lit.

Critères d'accessibilité : le message est lu par le lecteur d'écran.

Statut : ☐ OK ☐ KO — Version / date / testeur
