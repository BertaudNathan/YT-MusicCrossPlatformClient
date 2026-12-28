# ADR 0011 — Lecture des titres : flux résolus et relayés par le serveur

- Statut : accepté
- Date : 2026-12-10

## Contexte

US-PLAYER-01 demande de lire un titre, le mettre en pause, passer au suivant ou au précédent
et se déplacer dans le titre. [sources-donnees.md](../conventions/sources-donnees.md)
prévoyait de résoudre les URL de flux sur l'appareil avec `youtube_explode_dart`.

Essais du 10/12/2026 depuis un poste Windows :

- **`youtube_explode_dart` 3.1.0, sur l'appareil.** Le client Android (par défaut) donne une
  URL qui ne sert que le premier Mo : toute requête plus longue ou plus loin répond 403
  (exigence de « PO token » de YouTube sur l'audio seul). Avec le solveur de défis JavaScript
  branché, les clients TV et web renvoient des flux sans URL, que la bibliothèque ne sait pas
  lire. Aucun titre ne se lit en entier.
- **`yt-dlp` 2026.12.6, avec Deno** (solveur `yt-dlp-ejs`) : flux Opus/WebM 160 kbit/s ou
  AAC/MP4 du client TV, résolu en 2 à 3 s. YouTube ne le sert qu'après la durée de la publicité
  d'avant-titre (`available_at`, 4 à 6 s mesurés) : avant, 403 ; après, le titre entier
  (206), par requêtes `Range` de 10 Mo au plus.

yt-dlp est en Python et lance Deno : il ne tourne pas dans l'app. Les URL `googlevideo.com`
sont liées à l'adresse IP qui les a demandées : celle du serveur.

## Décision

- **Le serveur résout et relaie l'audio** : `GET /v1/streams/{videoId}`, connexion
  obligatoire (jeton vérifié comme pour la recherche, ADR 0010), requêtes `Range` acceptées
  (déplacement dans le titre). Le serveur résout le flux avec `yt-dlp[default,deno]`
  (Unlicense ; Deno MIT), sans compte ni cookie, attend `available_at`, puis transmet les
  octets de `googlevideo.com` par morceaux de 10 Mo au plus.
- **Préparation avant lecture** : `HEAD /v1/streams/{videoId}` résout le titre et attend
  `available_at` sans rien relayer. Les lecteurs abandonnent un flux muet trop longtemps
  (mpv, réglé par `media_kit` à 5 s non modifiables ; ExoPlayer, 8 s par défaut) : l'app
  prépare chaque titre (30 s de patience) avant de confier l'adresse au lecteur, dont le
  `GET` trouve alors la résolution en cache et répond en moins d'une seconde.
- **Préchargement** : à chaque titre lu, l'app garde prêts le titre en cours, les 10
  suivants et les 2 précédents, dans cet ordre de priorité, 3 préparations à la fois au plus
  (le titre choisi passe devant). Une préparation en cours n'est jamais relancée : changer de
  titre la laisse se terminer, et y revenir attend la même requête. Une préparation réussie
  sert 30 min (le serveur garde la résolution 1 h au plus) ; un échec n'est retenté que si le
  titre est demandé. Le jeton est relu à chaque lecture, jamais gardé avec la préparation.
- **Choix du flux** : le meilleur débit audio, ou celui demandé par `quality` (ADR 0016) ; `container=mp4` (AAC) pour iOS et macOS, qui
  ne lisent pas l'Opus/WebM. Le choix de la qualité viendra avec US-PLAYER-05.
- **Résolution en mémoire**, une heure au plus et avant l'expiration de l'URL, par titre et
  sans lien avec le compte. URL de flux jamais écrites ni journalisées ; le journal d'accès
  n'écrit que le gabarit de route, pas l'identifiant du titre (ADR 0005).
- **Défense** : identifiant de vidéo validé (11 caractères `[A-Za-z0-9_-]`) avant toute
  résolution, URL YouTube construite par le serveur, extracteur YouTube seul, octets relayés
  seulement depuis `https://*.googlevideo.com` (A10), pas de composant distant de yt-dlp.
  googlevideo renvoie parfois (HTTP 302) vers un autre de ses serveurs : la redirection est
  suivie 3 fois au plus, et seulement vers `https://*.googlevideo.com` sans identifiants ni
  port.
- **Lecture dans l'app** avec `just_audio` 0.10.6 (Apache-2.0), derrière l'interface
  `AudioEngine`, qui ouvre l'adresse du serveur avec `Authorization: Bearer` (jamais le jeton
  dans l'URL). Sous Windows et Linux, `just_audio_media_kit` 2.1.0 (Unlicense) et
  `media_kit_libs_audio` 1.0.7 (MIT, libmpv LGPL).
- **Erreur de flux** (titre indisponible, réseau, serveur) : message affiché et annoncé, puis
  titre suivant, sans plantage.
- **Web reporté** : l'élément audio du navigateur ne peut pas envoyer l'en-tête
  `Authorization`. Toucher un titre affiche « La lecture est disponible dans l'app
  installée ». À reprendre avec un jeton de flux à usage unique (ADR dédié).
- **Vie privée** : YouTube voit l'IP du serveur, plus celle de l'utilisateur. Le serveur voit
  quel titre est demandé et l'IP de l'appareil, le temps de la requête (registre RGPD, T7).

## Conséquences

- La lecture marche sous Windows, Android, iOS, macOS et Linux. Le premier son arrive après
  7 à 9 s (résolution + attente de YouTube) ; grâce au préchargement, les titres voisins
  démarrent en moins de 2 s.
- Chaque titre lancé fait préparer jusqu'à 12 autres titres par le serveur : plus de
  résolutions yt-dlp, et le serveur voit aussi les titres à venir de la file (T7).
- Bande passante du serveur : environ 1,2 Mo par minute d'écoute et par utilisateur, en
  entrée et en sortie. À dimensionner avant d'héberger (cahier des charges, Q2).
- Image Docker plus lourde (Deno, environ 100 Mo). yt-dlp casse quand YouTube change :
  Dependabot le met à jour, et les tests de contrat quotidiens (`contract.yml`, à ajouter)
  doivent couvrir la résolution.
- Relayer YouTube s'écarte de ses conditions d'utilisation, comme tout client tiers : projet
  étudiant, sans publicité ni revente, rien n'est conservé, sauf si une personne active le
  cache audio de son serveur privé ([ADR 0033](0033-cache-audio-d-un-serveur-prive.md)).
- `youtube_explode_dart` n'est plus utilisé.
