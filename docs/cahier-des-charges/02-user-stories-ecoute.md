# 2. User stories — écoute

Format : *En tant que… je veux… afin de…*. Prio (MoSCoW) et taille : voir le
[README](README.md). La version cible est définie dans
[04-priorisation-et-jalons.md](04-priorisation-et-jalons.md). Les critères d'acceptation
listés sont le minimum ; les scénarios `REC-*` les vérifient de bout en bout.

## AUTH — Connexion et compte

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-AUTH-01 | En tant qu'utilisateur, je veux me connecter avec mon compte YouTube Music par un code à saisir sur la page Google, afin d'accéder à ma musique sans donner mon mot de passe à l'app | M | M | 0.2 |
| US-AUTH-02 | En tant qu'utilisateur non connecté, je ne veux voir que la connexion et les pages légales, afin que personne n'accède au contenu sans compte | M | S | 0.2 |
| US-AUTH-03 | En tant qu'utilisateur, je veux que ma session soit restaurée au lancement, même sans réseau, afin de ne pas me reconnecter à chaque fois | M | S | 0.2 |
| US-AUTH-04 | En tant qu'utilisateur avec plusieurs chaînes, je veux choisir mon compte ou compte de marque, afin d'écouter le bon profil | S | S | 0.2 |
| US-AUTH-05 | En tant qu'utilisateur, je veux me déconnecter en gardant ou non mes données locales, afin de choisir entre retrouver ma rétrospective et tout effacer | M | M | 0.2 |
| US-AUTH-06 | En tant qu'utilisateur dont la session a expiré, je veux me reconnecter sans rien perdre, afin de reprendre là où j'en étais | M | S | 0.2 |
| US-AUTH-07 | En tant qu'utilisateur partageant un appareil, je veux que les données d'un autre compte me restent invisibles, afin de protéger la vie privée de chacun | M | M | 0.2 |

Critères d'acceptation :

- **US-AUTH-01** : le code est affiché en gros, copiable, lu caractère par caractère par le
  lecteur d'écran, avec son délai d'expiration et un bouton pour en obtenir un nouveau ; la
  page Google s'ouvre dans le navigateur système, jamais dans une WebView ; hors-ligne, un
  message explique que la première connexion exige le réseau (`REC-AUTH-002`, `REC-AUTH-003`).
- **US-AUTH-02** : toute route non publique, y compris par lien profond, redirige vers la
  connexion, puis vers la route demandée une fois connecté (`REC-AUTH-001`).
- **US-AUTH-05** : la case « Supprimer aussi mes données de cet appareil » est décochée par
  défaut et affiche la taille occupée ; sans elle, historique et téléchargements sont retrouvés
  à la reconnexion du même compte (`REC-AUTH-008`, `REC-OFFLINE-005`).
- **US-AUTH-07** : vérifié par `REC-AUTH-006` ; aucun identifiant de compte en clair sur le disque.

## PLAYER — Lecture

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-PLAYER-01 | En tant qu'auditeur, je veux lire, mettre en pause, passer au titre suivant ou précédent et me déplacer dans le titre, afin de contrôler mon écoute | M | M | 0.3 |
| US-PLAYER-02 | En tant qu'auditeur mobile, je veux que la lecture continue écran verrouillé ou app en arrière-plan, avec les contrôles du système, afin d'écouter en faisant autre chose | M | M | 0.3 |
| US-PLAYER-03 | En tant qu'auditeur, je veux un mini-lecteur toujours visible et un lecteur plein écran, afin de garder la main sur la lecture où que je sois | M | S | 0.3 |
| US-PLAYER-04 | En tant qu'utilisateur de clavier, je veux des raccourcis (espace, flèches, touches média), afin de piloter la lecture sans souris | M | S | 0.3 |
| US-PLAYER-05 | En tant qu'auditeur, je veux choisir la qualité audio, distincte en Wi-Fi et en données mobiles, afin de maîtriser mon forfait | S | S | 0.3 |
| US-PLAYER-06 | En tant qu'auditeur, je veux que la lecture reprenne là où je l'avais laissée au relancement, afin de ne pas chercher ma position | S | S | 0.3 |
| US-PLAYER-07 | En tant qu'auditeur, je veux une minuterie de mise en veille, afin de m'endormir en musique | C | S | 1.1 |
| US-PLAYER-08 | En tant qu'auditeur, je veux un enchaînement sans blanc et un fondu entre les titres, afin d'écouter les albums comme prévu | C | M | 1.2 |

Critères d'acceptation :

- **US-PLAYER-01** : chaque contrôle est une cible ≥ 48×48 dp avec un label ; le changement de
  titre est annoncé au lecteur d'écran ; une erreur de flux affiche un message et passe au
  titre suivant, sans plantage (`REC-OFFLINE-003`).
- **US-PLAYER-02** : contrôles sur l'écran verrouillé (Android, iOS), dans la zone de
  notification, et via les touches média sur desktop ; titre, artiste et pochette affichés.

## QUEUE — File d'attente

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-QUEUE-01 | En tant qu'auditeur, je veux voir la file d'attente, afin de savoir ce qui va suivre | M | S | 0.3 |
| US-QUEUE-02 | En tant qu'auditeur, je veux « lire ensuite » ou « ajouter à la file » depuis n'importe quel titre, afin de composer mon écoute | M | S | 0.3 |
| US-QUEUE-03 | En tant qu'auditeur, je veux réordonner et retirer des titres de la file, au doigt comme au clavier, afin de l'ajuster | M | M | 0.3 |
| US-QUEUE-04 | En tant qu'auditeur, je veux les modes aléatoire et répétition (file, titre), afin de varier l'écoute | M | S | 0.3 |
| US-QUEUE-05 | En tant qu'auditeur, je veux que la lecture enchaîne sur une radio quand la file est finie, afin que la musique ne s'arrête pas | S | S | 1.1 |

Critères d'acceptation :

- **US-QUEUE-03** : le glisser-déposer a une alternative accessible (boutons « monter » /
  « descendre » ou actions du lecteur d'écran) ; hors-ligne, la file n'affiche que les titres
  disponibles.

## SEARCH — Recherche

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-SEARCH-01 | En tant qu'utilisateur, je veux rechercher titres, albums, artistes et playlists, avec des résultats filtrables, afin de trouver vite ce que je veux écouter | M | M | 0.3 |
| US-SEARCH-02 | En tant qu'utilisateur, je veux des suggestions pendant la saisie et mes recherches récentes, afin de taper moins | S | S | 0.3 |
| US-SEARCH-03 | En tant qu'utilisateur hors-ligne, je veux rechercher dans mon contenu local, avec une mention claire, afin de trouver ce que je peux écouter | M | S | 0.5 |

Critères d'acceptation :

- **US-SEARCH-01** : le nombre de résultats est annoncé au lecteur d'écran ; les recherches
  récentes restent sur l'appareil et sont effaçables.

## LIBRARY — Bibliothèque et titres aimés

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-LIBRARY-01 | En tant qu'utilisateur, je veux retrouver ma bibliothèque (playlists, albums, artistes, titres aimés), afin d'accéder à ma musique | M | M | 0.4 |
| US-LIBRARY-02 | En tant qu'utilisateur, je veux aimer ou ne plus aimer un titre, synchronisé avec mon compte, afin de garder mes favoris partout | M | S | 0.4 |
| US-LIBRARY-03 | En tant qu'utilisateur, je veux ajouter ou retirer un album ou une playlist de ma bibliothèque, afin de l'organiser | M | S | 0.4 |
| US-LIBRARY-04 | En tant qu'utilisateur, je veux trier et filtrer ma bibliothèque, afin de m'y retrouver | S | S | 0.4 |
| US-LIBRARY-05 | En tant qu'utilisateur, je veux consulter la page d'un artiste et d'un album, afin d'explorer leur discographie | M | M | 0.4 |

Critères d'acceptation :

- **US-LIBRARY-02** : appliqué immédiatement, même hors-ligne, puis envoyé au compte via
  l'outbox ; visible sur music.youtube.com une fois synchronisé.

## PLAYLIST — Playlists

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-PLAYLIST-01 | En tant qu'utilisateur, je veux créer une playlist (nom, description, visibilité), afin de regrouper des titres | M | S | 0.4 |
| US-PLAYLIST-02 | En tant qu'utilisateur, je veux ajouter un titre à une playlist depuis n'importe où, afin de l'enrichir sans changer d'écran | M | S | 0.4 |
| US-PLAYLIST-03 | En tant qu'utilisateur, je veux retirer et réordonner les titres d'une playlist, afin de la soigner | M | M | 0.4 |
| US-PLAYLIST-04 | En tant qu'utilisateur, je veux renommer ou supprimer une playlist, avec confirmation, afin de la gérer | M | S | 0.4 |
| US-PLAYLIST-05 | En tant qu'utilisateur hors-ligne, je veux modifier mes playlists et les voir synchronisées au retour du réseau, sans perte, afin de ne pas dépendre du réseau | M | M | 0.4 |

Critères d'acceptation :

- **US-PLAYLIST-05** : synchronisation par opérations (ajout, retrait, déplacement) ; en cas
  de conflit l'utilisateur est prévenu, jamais de perte silencieuse (`REC-OFFLINE-002`).

## HOME — Découverte

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-HOME-01 | En tant qu'utilisateur, je veux un accueil avec mes recommandations et mes écoutes récentes, afin de lancer de la musique en un geste | S | M | 1.1 |
| US-HOME-02 | En tant qu'utilisateur, je veux lancer une radio à partir d'un titre ou d'un artiste, afin de découvrir des titres proches | S | S | 1.1 |
| US-HOME-03 | En tant qu'utilisateur, je veux parcourir les ambiances et genres, afin de trouver de la musique selon le moment | C | S | 1.1 |

Critères d'acceptation :

- **US-HOME-01** : hors-ligne, l'accueil affiche la dernière version en cache, datée.

## LYRICS — Paroles

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-LYRICS-01 | En tant qu'auditeur, je veux voir les paroles du titre en cours, afin de chanter ou de comprendre | S | S | 1.1 |
| US-LYRICS-02 | En tant qu'auditeur, je veux des paroles synchronisées qui défilent avec la musique et me placer sur une ligne en la touchant, afin de suivre le texte | S | M | 1.1 |
| US-LYRICS-03 | En tant qu'auditeur hors-ligne, je veux les paroles des titres téléchargés, afin de les avoir partout | S | S | 1.1 |

Critères d'acceptation :

- **US-LYRICS-02** : défilement automatique désactivable et respectueux de la réduction des
  animations ; lecture d'écran des lignes sans annonces répétées à chaque changement de ligne.

## VIDEO — Clips

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-VIDEO-01 | En tant qu'auditeur, je veux basculer entre l'audio et le clip d'un titre sans perdre ma position, afin de regarder le clip quand je veux | C | M | 1.2 |
| US-VIDEO-02 | En tant que spectateur, je veux le plein écran et l'image dans l'image, afin de regarder confortablement | C | M | 1.2 |
