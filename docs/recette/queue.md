# Cahier de recette — File d'attente

Scénarios de US-QUEUE-01 à 05 ; les gestes de US-QUEUE-06 sont dans `REC-PLAYER-009` ([cahier des charges](../cahier-des-charges.md)). Format :
[tests.md](../conventions/tests.md). La file vit en mémoire le temps de la session de lecture :
elle n'est ni enregistrée ni envoyée, et disparaît à la déconnexion (`REC-PLAYER-003`).

## REC-QUEUE-001 — Voir la file d'attente

Priorité : haute | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/player/presentation/queue_page_test.dart, app/test/core/routing/queue_route_test.dart

Préconditions : utilisateur connecté, un titre de la recherche « daft punk » en lecture,
lecteur d'écran actif.

Étapes :

1. Toucher « File d'attente » dans le mini-lecteur.
2. Toucher un titre de « À suivre ».
3. Aller jusqu'au dernier titre de la file.
4. Ouvrir `/queue` par lien profond sans être connecté.

Résultat attendu :

- Étape 1 : la page « File d'attente » montre « En cours » (titre, artistes, pochette) puis
  « À suivre », dans l'ordre de lecture ; les deux intitulés sont lus comme des titres. Le
  mini-lecteur reste dessous, sans bouton « File d'attente ».
- Étape 2 : ce titre démarre et passe dans « En cours ».
- Étape 3 : « Aucun titre après celui-ci. ».
- Étape 4 : la page de connexion s'affiche (`REC-AUTH-001`).
- Sans titre en lecture : « Rien en lecture » et l'invitation à chercher un titre.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-QUEUE-002 — Lire ensuite, ajouter à la file

Priorité : haute | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/search/presentation/search_queue_actions_test.dart, app/test/features/player/application/queue_actions_test.dart

Préconditions : utilisateur connecté, réseau disponible.

Étapes :

1. Sans rien en lecture, rechercher « daft punk », ouvrir le menu « Autres actions pour
   Instant Crush » et choisir « Ajouter à la file ».
2. Dans les résultats, choisir « Lire ensuite » sur « Digital Love ».
3. Choisir « Ajouter à la file » sur un autre titre, puis ouvrir la file.
4. Refaire l'étape 2 au clavier seul (Tab jusqu'au menu, Entrée, flèches, Entrée).

Résultat attendu :

- Étape 1 : « Instant Crush » démarre ; « Instant Crush ajouté à la file » s'affiche et est lu.
- Étape 2 : « Digital Love sera lu ensuite » ; le titre en cours continue sans coupure.
- Étape 3 : « Digital Love » suit le titre en cours, le titre ajouté est le dernier.
- Étape 4 : même résultat qu'à l'étape 2.
- Les albums, artistes et playlists n'ont pas de menu ; le menu est un bouton distinct du
  résultat, d'au moins 48 dp, lu « Autres actions pour … ».

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-QUEUE-003 — Réordonner et retirer, au doigt, au clavier, au lecteur d'écran

Priorité : haute | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/player/presentation/queue_page_test.dart, app/test/core/ui/components/queue_track_tile_test.dart

Préconditions : au moins quatre titres dans la file, la page « File d'attente » ouverte.

Étapes :

1. Glisser le troisième titre de « À suivre » en première position (poignée, ou appui long
   sur mobile).
2. Au clavier : ouvrir le menu d'un titre et choisir « Monter », puis « Descendre ».
3. Avec TalkBack ou VoiceOver, sur un titre : actions « Monter », « Descendre », « Retirer de
   la file ».
4. Choisir « Retirer de la file » sur un titre.

Résultat attendu :

- Étapes 1 à 3 : l'ordre change aussitôt et la lecture en cours n'est pas interrompue ; les
  titres déplacés sont préparés d'avance comme les autres.
- « Monter » n'est pas proposé au premier titre à suivre, ni « Descendre » au dernier.
- Étape 4 : le titre disparaît ; « … retiré de la file » est annoncé. Le titre en cours ne
  peut pas être retiré.

Critères d'accessibilité : tout se fait sans glisser-déposer ; cibles ≥ 48 dp ; contrastes
conformes en thèmes clair et sombre.

Hors-ligne : le critère « la file n'affiche que les titres disponibles » attend les
téléchargements (US-OFFLINE) et la sonde de connectivité ; d'ici là, un titre illisible
affiche un message et passe au suivant (`REC-PLAYER-003`).

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-QUEUE-004 — Aléatoire et répétition

Priorité : haute | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/player/domain/playback_queue_edits_test.dart, app/test/features/player/application/queue_actions_test.dart, app/test/features/player/presentation/player_bar_test.dart, app/test/core/ui/components/mini_player_test.dart

Préconditions : au moins cinq titres dans la file, la page « File d'attente » ouverte. Les
boutons sont dans le mini-lecteur, de part et d'autre de précédent / lecture / suivant ; sur
un téléphone (largeur < 600 dp), ces contrôles occupent une seconde ligne sous le titre.

Étapes :

1. Toucher « Lecture aléatoire », puis la toucher de nouveau.
2. Toucher la répétition jusqu'à « Répétition : la file » ; laisser le dernier titre finir.
3. Toucher la répétition : « Répétition : le titre » ; laisser le titre finir.
4. Toucher la répétition : « Répétition : désactivée ».

Résultat attendu :

- Étape 1 : les titres à suivre changent d'ordre, le titre en cours continue ; le bouton est
  lu « sélectionné » et son icône change. Désactivé, l'ordre d'origine revient (titres ajoutés
  entre-temps compris).
- Étape 2 : après le dernier titre, le premier démarre ; « Titre suivant » reste actif.
- Étape 3 : le même titre recommence au début.
- Étape 4 : la lecture s'arrête après le dernier titre.
- Si tous les titres sont illisibles en répétition de la file, la lecture s'arrête au
  dernier au lieu de boucler.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-QUEUE-005 — Continuer avec une radio

Priorité : moyenne | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/player/application/queue_continuation_test.dart, app/test/features/search/presentation/queue_continuation_provider_test.dart, app/test/core/routing/queue_continuation_route_test.dart, app/test/features/settings/presentation/settings_page_test.dart

Préconditions : utilisateur connecté, réseau disponible, répétition désactivée, « Continuer avec
une radio » activé dans les paramètres (par défaut).

Étapes :

1. Lire l'avant-dernier titre d'un album, passer au dernier et ouvrir la file d'attente.
2. Laisser le dernier titre finir, sur un téléphone écran verrouillé.
3. Lire le dernier titre d'un autre album avec la répétition de la file.
4. Répétition désactivée, lire le dernier titre téléchargé d'un album en mode avion.
5. Désactiver « Continuer avec une radio » et refaire l'étape 1, puis laisser le titre finir.

Résultat attendu :

- Étape 1 : des titres proches du dernier s'ajoutent à la fin de la file, sans ceux qu'elle a
  déjà ; le titre en cours n'est pas interrompu.
- Étape 2 : le premier titre ajouté s'enchaîne sans intervention.
- Étape 3 : rien ne s'ajoute ; l'album recommence.
- Étape 4 : la lecture s'arrête après le titre, sans message.
- Étape 5 : rien ne s'ajoute ; la lecture s'arrête après le dernier titre.

Critères d'accessibilité : le réglage est annoncé comme un interrupteur avec son état ; cible
≥ 48 dp.

Statut : ☐ OK ☐ KO — Version / date / testeur
