# Cahier des charges — Client YouTube Music multiplateforme

- Version : 1.0 (brouillon soumis à validation)
- Date : 2026-12-07
- Statut : à valider

Ce document décrit **quoi** construire et **pourquoi**. Le **comment** (règles de
code, de test, de sécurité) est détaillé dans [CLAUDE.md](../CLAUDE.md) et
[docs/conventions/](conventions/) ; les décisions structurantes dans [docs/adr/](adr/).
En cas de contradiction, les conventions font foi et ce document est corrigé.

## Sommaire

- [Conventions de lecture](#conventions-de-lecture)
- [1. Contexte et besoins](#1-contexte-et-besoins)
- [2. User stories, partie écoute](#2-user-stories-partie-écoute)
- [3. User stories, partie données](#3-user-stories-partie-données)
- [4. Priorisation et jalons](#4-priorisation-et-jalons)
- [5. Choix techniques et justifications](#5-choix-techniques-et-justifications)
- [6. Contraintes](#6-contraintes)
- [7. Risques et questions ouvertes](#7-risques-et-questions-ouvertes)

Vocabulaire métier : [glossaire](glossaire.md).

## Conventions de lecture

- **Identifiants** : besoins `BF-xx` (fonctionnels) et `BNF-xx` (non fonctionnels) ; user
  stories `US-<EPIC>-nn` ; scénarios de recette `REC-<THEME>-nnn` (définis dans les fichiers
  de conventions, puis détaillés dans `docs/recette/`).
- **Priorité** (méthode MoSCoW, voir [§4](#4-priorisation-et-jalons)) : **M** = indispensable
  au MVP, **S** = important, **C** = souhaitable, **W** = exclu de cette version.
- **Taille** : estimation relative **S** (≤ 2 jours), **M** (≤ 1 semaine), **L** (> 1 semaine,
  à découper avant d'être développée).

## 1. Contexte et besoins

### 1.1 Contexte

YouTube Music possède l'un des plus grands catalogues musicaux (titres officiels, versions
live, remix, reprises) mais ses applications sont jugées moins abouties que celles de Spotify :
gestion de la file d'attente, mode hors-ligne, client de bureau (pas d'application native),
statistiques personnelles (le « Recap » est limité et opaque).

Le projet, mené dans un cadre pédagogique, vise un **client YouTube Music unique pour le web,
Windows, macOS, Linux, Android et iOS**, dont l'ergonomie se rapproche de Spotify, tout en
appliquant des pratiques d'ingénierie exigeantes (TDD, DDD, sécurité OWASP, accessibilité
RGAA, RGPD dès la conception).

YouTube Music n'offre **pas d'API publique officielle**. Les données passent par
`ytmusicapi` (bibliothèque Python non officielle) derrière un serveur du projet, et les flux
audio sont résolus sur l'appareil ([sources-donnees.md](conventions/sources-donnees.md)).

### 1.2 Objectifs

| # | Objectif | Indicateur de réussite |
|---|---|---|
| O1 | Écouter son compte YouTube Music sur tous ses appareils avec une seule application | les 6 plateformes construites par la CI ; parcours connexion → lecture validé sur chacune |
| O2 | Offrir une expérience de lecture comparable à Spotify | file d'attente complète, lecture en arrière-plan et contrôles système sur mobile et desktop |
| O3 | Rester utilisable sans réseau | tous les scénarios `REC-OFFLINE-*` passent en mode avion |
| O4 | Garder l'activité cohérente avec le compte YouTube | likes et playlists visibles sur music.youtube.com ; les écoutes n'y remontent pas (US-STATS-01, exclue) |
| O5 | Donner à l'utilisateur ses propres statistiques et une rétrospective annuelle | tops et minutes conformes à un jeu d'écoutes connu (`REC-STATS-004`) |
| O6 | Protéger la vie privée : personne d'autre que l'utilisateur ne peut relier ses écoutes à lui | aucune donnée d'écoute identifiable hors de l'appareil ; revue RGPD sans réserve |
| O7 | Être accessible | RGAA 4.1 / WCAG 2.2 niveau AA sur les parcours principaux, vérifié par tests et audit manuel |

### 1.3 Personas

| Persona | Profil | Attentes principales |
|---|---|---|
| **Léa**, 22 ans, étudiante | Android, trajets en métro sans réseau, forfait limité | téléchargements, Wi-Fi uniquement, lecture fiable hors-ligne |
| **Karim**, 34 ans, développeur | Windows au travail, iPhone le reste du temps, utilise surtout le clavier | client desktop, raccourcis clavier, reprendre l'écoute d'un appareil à l'autre |
| **Sophie**, 45 ans, malvoyante | iPhone avec VoiceOver, texte agrandi à 200 % | tout utilisable au lecteur d'écran, annonces claires, aucune information portée par la couleur seule |
| **Tom**, 28 ans, passionné de statistiques | plusieurs appareils, écoute beaucoup | tops précis, minutes écoutées, rétrospective de fin d'année, sans être pisté |

### 1.4 Périmètre

**Inclus**

- Connexion obligatoire à un compte YouTube Music (comptes de marque compris).
- Lecture audio, file d'attente, recherche, bibliothèque, likes, playlists, recommandations.
- Mode hors-ligne : consultation, écritures différées, téléchargements chiffrés.
- Paroles synchronisées, clips vidéo.
- Historique d'écoute local, statistiques annuelles, rétrospective « Mon année en musique ».
- Synchronisation entre appareils (lecture en cours ; statistiques et données propres à l'app
  chiffrées de bout en bout).
- Widgets Android et iOS, notification des nouvelles sorties, statut Discord facultatif.
- Français et anglais, thèmes clair et sombre, contraste élevé.

**Exclus** (voir aussi les stories **W**)

- Mode invité, création de compte YouTube, abonnement ou paiement.
- Export de fichiers audio hors de l'application.
- Podcasts, mise en ligne de sa propre musique, fonctions sociales (amis, commentaires).
- Android Auto, CarPlay, montres connectées, Chromecast et AirPlay (versions ultérieures).
- Envoi des écoutes à l'historique YouTube (US-STATS-01) : aucune API officielle ne le permet.
- Publication sur les stores (voir [§7](#7-risques-et-questions-ouvertes), R3).

### 1.5 Besoins fonctionnels

| ID | Besoin | Epic |
|---|---|---|
| BF-01 | Se connecter avec son compte YouTube Music ; aucun contenu sans session valide | AUTH |
| BF-02 | Rechercher titres, albums, artistes, playlists et clips | SEARCH |
| BF-03 | Écouter un titre, un album, une playlist ou une radio, en arrière-plan, avec les contrôles du système et un widget sur mobile | PLAYER |
| BF-04 | Gérer la file d'attente : ajouter, lire ensuite, réordonner, retirer, aléatoire, répétition | QUEUE |
| BF-05 | Consulter et modifier sa bibliothèque et ses titres aimés, synchronisés avec le compte | LIBRARY |
| BF-06 | Ouvrir et écouter ses playlists ; les créer, modifier, réordonner et supprimer | PLAYLIST |
| BF-07 | Découvrir de la musique : accueil personnalisé, radios, titres similaires, nouvelles sorties | HOME |
| BF-08 | Afficher les paroles, synchronisées quand elles existent | LYRICS |
| BF-09 | Regarder le clip d'un titre et basculer entre audio et vidéo | VIDEO |
| BF-10 | Utiliser l'application sans réseau et télécharger des titres | OFFLINE |
| BF-11 | Faire compter ses écoutes dans l'historique YouTube (exclu de cette version, US-STATS-01) | STATS |
| BF-12 | Consulter ses statistiques annuelles et sa rétrospective, et partager celle-ci | STATS |
| BF-13 | Retrouver sur ses autres appareils sa lecture, ses statistiques et ce que YouTube ne garde pas | SYNC |
| BF-14 | Maîtriser ses données : réglages, export, suppression, conservation | PRIVACY |
| BF-15 | Choisir langue, thème, qualité audio, stockage | SETTINGS |
| BF-16 | Montrer, si on le veut, le titre écouté sur son profil Discord | PLAYER |

### 1.6 Besoins non fonctionnels

| ID | Besoin | Cible | Détail |
|---|---|---|---|
| BNF-01 | Plateformes | web, Windows 10+, macOS 12+, Linux (Ubuntu 22.04+), Android 8+, iOS 15+ | navigateurs : deux dernières versions de Chrome, Edge, Firefox, Safari |
| BNF-02 | Démarrage à froid | < 2 s sur un Android milieu de gamme | session restaurée sans réseau |
| BNF-03 | Début de lecture | < 1,5 s en streaming (4G), < 300 ms pour un titre téléchargé | |
| BNF-04 | Fluidité | 60 images/s en défilement de listes de 1 000 titres | listes virtualisées |
| BNF-05 | Hors-ligne | aucune fonctionnalité ne plante ni ne bloque sans réseau | [§6](#6-contraintes), [offline.md](conventions/offline.md) |
| BNF-06 | Accessibilité | RGAA 4.1 / WCAG 2.2 AA | [§6](#6-contraintes) |
| BNF-07 | Sécurité | OWASP Top 10, MASVS L1, OWASP API Top 10 | [§6](#6-contraintes) |
| BNF-08 | Vie privée | RGPD, protection dès la conception, aucun traceur | [§6](#6-contraintes) |
| BNF-09 | Langues | anglais et français, ajout d'une langue sans toucher au code | [i18n.md](conventions/i18n.md) |
| BNF-10 | Qualité | couverture ≥ 90 %, 0 avertissement d'analyse, fonctions ≤ 30 lignes | [tests.md](conventions/tests.md) |
| BNF-11 | Maintenabilité | DDD, source de données remplaçable sans toucher au domaine | [ADR 0001](adr/0001-monorepo-flutter-et-serveur-python.md) |
| BNF-12 | Résilience aux changements YouTube | panne de décodage détectée en moins de 24 h | tests de contrat quotidiens |

## 2. User stories, partie écoute

Format : *En tant que… je veux… afin de…*. Prio (MoSCoW) et taille : voir le
[conventions de lecture](#conventions-de-lecture). La version cible est définie dans
[§4](#4-priorisation-et-jalons). Les critères d'acceptation
listés sont le minimum ; les scénarios `REC-*` les vérifient de bout en bout.

### AUTH — Connexion et compte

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
- **US-AUTH-04** : le compte Google ou le compte de marque se choisit sur la page Google
  (le jeton est lié à une seule chaîne) ; l'accueil affiche la chaîne connectée et « Changer de
  compte » déconnecte en gardant les données puis affiche un nouveau code (`REC-AUTH-010`).
- **US-AUTH-05** : la case « Supprimer aussi mes données de cet appareil » est décochée par
  défaut et affiche la taille occupée ; sans elle, historique et téléchargements sont retrouvés
  à la reconnexion du même compte (`REC-AUTH-008`, `REC-OFFLINE-005`).
- **US-AUTH-07** : vérifié par `REC-AUTH-006` ; aucun identifiant de compte en clair sur le disque.

### PLAYER — Lecture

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
| US-PLAYER-09 | En tant qu'auditeur sur écran tactile, je veux balayer la pochette du lecteur plein écran sur les côtés pour changer de titre, et vers le bas pour le réduire, afin de le piloter d'une main comme dans les applications de musique courantes | S | S | 0.3 |
| US-PLAYER-10 | En tant qu'auditeur sur écran tactile, je veux balayer le mini-lecteur vers le haut pour ouvrir le plein écran, et sur les côtés pour changer de titre, afin de ne pas viser de petits boutons | S | S | 0.3 |
| US-PLAYER-11 | En tant que personne qui héberge son propre serveur, je veux qu'il garde l'audio des titres déjà lus, dans une limite de taille que je choisis, afin que ces titres démarrent sans attendre YouTube | S | M | 0.5 |
| US-PLAYER-12 | En tant qu'auditeur mobile, je veux un widget sur l'écran d'accueil avec le titre en cours et les boutons de lecture, afin de piloter la musique sans ouvrir l'app | C | M | 1.1 |
| US-PLAYER-13 | En tant qu'auditeur sur ordinateur, je veux afficher le titre que j'écoute sur mon profil Discord, si je l'active, afin de le montrer à mes amis | C | S | 1.2 |

Critères d'acceptation :

- **US-PLAYER-01** : chaque contrôle est une cible ≥ 48×48 dp avec un label ; le changement de
  titre est annoncé au lecteur d'écran ; une erreur de flux affiche un message et passe au
  titre suivant, sans plantage (`REC-OFFLINE-003`).
  Lecture sur Windows, Android, iOS, macOS et Linux ; reportée sur le web
  ([ADR 0011](adr/0011-lecture-relayee-par-le-serveur.md)). Recette :
  [REC-PLAYER-001 à 003](recette/player.md).
- **US-PLAYER-03** : la pochette ou le titre du mini-lecteur ouvrent le lecteur plein écran
  (route `/player`, protégée) ; « Réduire le lecteur » y ramène. Sur un téléphone, les noms
  d'artiste et d'album du mini-lecteur ne sont pas des liens ; ils le restent sur un écran
  large. En paysage, le plein écran met le titre à côté des commandes, sous la pochette. Recette :
  [REC-PLAYER-005](recette/player.md).
- **US-PLAYER-04** : Espace = lecture/pause, ← / → = reculer/avancer de 5 s,
  Ctrl (Cmd sur macOS) + ← / → = titre précédent/suivant, sur les pages du compte et dans le
  plein écran. Un champ de texte garde ses touches et Espace active toujours le bouton qui a
  le focus. Les touches média passent par les contrôles du système (US-PLAYER-02). Le volume
  aux flèches haut/bas attendra un réglage du volume dans l'app. Recette :
  [REC-PLAYER-006](recette/player.md).
- **US-PLAYER-02** : contrôles sur l'écran verrouillé (Android, iOS), dans la zone de
  notification, et via les touches média sur desktop ; titre, artiste et pochette affichés.
  Avec `audio_service` (contrôles média de Windows par `audio_service_win`, MPRIS sous Linux
  par `audio_service_mpris`) : [ADR 0012](adr/0012-lecture-en-arriere-plan.md). Recette :
  [REC-PLAYER-004](recette/player.md).
- **US-PLAYER-05** : réglage « Qualité audio » : basse, normale ou haute, séparément en Wi-Fi
  (haute par défaut) et en données mobiles (normale par défaut) ; vaut pour l'appareil,
  à partir du titre suivant. Réseau inconnu = Wi-Fi. Demandée au relais par `quality`
  ([ADR 0016](adr/0016-qualite-audio-selon-le-reseau.md)). Recette :
  [REC-PLAYER-008](recette/player.md).
- **US-PLAYER-06** : au lancement, le lecteur retrouve la file, le titre et la position, en
  pause ; rien n'est chargé avant que l'utilisateur relance la lecture. Point de reprise
  gardé dans l'espace chiffré du compte, enregistré toutes les 10 s d'écoute et à chaque
  changement ; jamais montré à un autre compte ; pas de reprise sur le web
  ([ADR 0015](adr/0015-reprise-de-la-lecture.md)). Recette :
  [REC-PLAYER-007](recette/player.md).
- **US-PLAYER-09 et 10** (gestes tactiles) : au doigt ou au stylet seulement, jamais à la
  souris ni au pavé tactile. Un geste compte au-delà de 64 dp ou s'il est rapide (≥ 300 dp/s).
  Dans le plein écran, la pochette reçoit les gestes de côté et tout le lecteur ceux vers le
  haut et le bas ; la barre de position garde les siens, et la page aussi quand elle défile. Sur les
  côtés, les pochettes de la file défilent comme un carrousel : la pochette voisine glisse à
  l'écran pendant le geste, et le titre dont la pochette s'arrête au centre est joué — vers
  la droite, toujours le titre précédent, même après 3 s. Rien au-delà du premier ou du
  dernier titre, même quand la file se répète. Un titre changé autrement (bouton, fin du
  titre) fait glisser le carrousel jusqu'à lui. Vers le bas : replie la file si elle
  est dépliée, sinon réduit le lecteur. Dans le mini-lecteur, la zone de la pochette et du
  titre reçoit les gestes et suit le doigt : vers la gauche = titre suivant, vers la droite
  = titre précédent, comme les boutons (retour au début après 3 s) ; vers le haut ouvre le
  plein écran. Gauche et droite sont inversées dans une langue écrite de droite à gauche.
  Chaque geste garde son bouton
  (WCAG 2.5.1) : les gestes ne sont pas exposés au lecteur d'écran, qui garde les boutons.
  Recette : [REC-PLAYER-009 et 010](recette/player.md).
- **US-PLAYER-11** (cache audio du serveur) : désactivé par défaut et réservé à un serveur
  privé ; dossier et taille maximale réglés dans `server/.env` (0 = pas de cache). Un titre
  n'est servi depuis le cache qu'une fois complet, par titre, format et qualité, sans appel à
  YouTube ; il est rempli pendant le relais. Limite atteinte : les titres lus il y a le plus
  longtemps partent d'abord, et une marge d'espace disque libre est toujours gardée. Cache
  plein, abîmé ou illisible : le titre est relayé comme sans cache. Aucun lien avec un
  compte ; jeton toujours vérifié ; rien à changer dans l'app (ADR 0033, qui revient sur
  « rien n'est conservé » de l'ADR 0011 ; `REC-PLAYER-011`).
- **US-PLAYER-12** : Android et iOS ; pochette, titre, artiste, précédent, lecture/pause,
  suivant ; toucher le widget ouvre le lecteur. Sans lecture en cours, il propose de reprendre
  la dernière ; sans session, il invite à se connecter et ne montre aucun titre. Son contenu
  est effacé à la déconnexion. Lisible au lecteur d'écran, en thèmes clair et sombre.
- **US-PLAYER-13** : Windows, macOS et Linux, avec l'application Discord ouverte sur le même
  ordinateur ; ailleurs, le réglage n'apparaît pas. **Désactivé par défaut** : l'activation
  explique que le titre écouté sera transmis à Discord et visible d'autres personnes. Seuls
  titre, artiste, pochette et avancement sont transmis, jamais le compte ni l'historique ; le
  statut disparaît en pause, à l'arrêt et dès la désactivation. Exception à la règle 10 de
  [CLAUDE.md](../CLAUDE.md) : ADR et registre RGPD avant tout code (Q5).

### QUEUE — File d'attente

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-QUEUE-01 | En tant qu'auditeur, je veux voir la file d'attente, afin de savoir ce qui va suivre | M | S | 0.3 |
| US-QUEUE-02 | En tant qu'auditeur, je veux « lire ensuite » ou « ajouter à la file » depuis n'importe quel titre, afin de composer mon écoute | M | S | 0.3 |
| US-QUEUE-03 | En tant qu'auditeur, je veux réordonner et retirer des titres de la file, au doigt comme au clavier, afin de l'ajuster | M | M | 0.3 |
| US-QUEUE-04 | En tant qu'auditeur, je veux les modes aléatoire et répétition (file, titre), afin de varier l'écoute | M | S | 0.3 |
| US-QUEUE-05 | En tant qu'auditeur, je veux que la lecture enchaîne sur une radio quand la file est finie, afin que la musique ne s'arrête pas | S | S | 1.1 |
| US-QUEUE-06 | En tant qu'auditeur sur écran tactile, je veux balayer la pochette du lecteur plein écran vers le haut pour déplier la file, afin de voir la suite sans viser le bouton | S | S | 0.3 |

Critères d'acceptation :

- **US-QUEUE-03** : le glisser-déposer a une alternative accessible (boutons « monter » /
  « descendre » ou actions du lecteur d'écran) ; hors-ligne, la file n'affiche que les titres
  disponibles (à venir avec les téléchargements et la sonde de connectivité).
- **US-QUEUE-05** : dès que le dernier titre de la file commence, sa radio est demandée et ses
  titres, sauf ceux que la file a déjà, s'ajoutent à la fin : la musique continue sans blanc, et
  ainsi de suite. Rien ne s'ajoute si la file ou le titre se répète, ni avant que l'utilisateur
  lance la lecture. Un titre ajouté à la main passe avant la radio. Sans réseau ou en cas
  d'échec, la radio est redemandée à la fin du titre, puis la file finit comme avant, sans
  message. Actif par défaut ; « Continuer avec une radio », dans les paramètres, l'arrête.
  Recette : [REC-QUEUE-005](recette/queue.md).
- **US-QUEUE-06** : mêmes règles de geste que US-PLAYER-09, partout sur le lecteur ; sur un
  téléphone, la file passe par-dessus le bas du lecteur, qui garde son titre, sa position et ses
  commandes ; la tirer vers le bas la replie ; la file dépliée au geste est
  gardée comme avec le bouton « File d'attente » (dépliée à la réouverture). Recette :
  [REC-PLAYER-009](recette/player.md).
- **US-QUEUE-01 à 04** : recette [REC-QUEUE-001 à 004](recette/queue.md).

### SEARCH — Recherche

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-SEARCH-01 | En tant qu'utilisateur, je veux rechercher titres, albums, artistes et playlists, avec des résultats filtrables, afin de trouver vite ce que je veux écouter | M | M | 0.3 |
| US-SEARCH-02 | En tant qu'utilisateur, je veux des suggestions pendant la saisie et mes recherches récentes, afin de taper moins | S | S | 0.3 |
| US-SEARCH-03 | En tant qu'utilisateur hors-ligne, je veux rechercher dans mon contenu local, avec une mention claire, afin de trouver ce que je peux écouter | M | S | 0.5 |

Critères d'acceptation :

- **US-SEARCH-01** : le nombre de résultats est annoncé au lecteur d'écran ; les recherches
  récentes restent sur l'appareil et sont effaçables ; leurs résultats se rouvrent sans
  réseau pendant 30 minutes, app relancée comprise. Résultats non personnalisés : YouTube
  Music refuse les jetons OAuth ([ADR 0010](adr/0010-recherche-anonyme-et-jeton-verifie.md)).
  Recette : [REC-SEARCH-001 à 004](recette/search.md).
- **US-SEARCH-02** : pendant la saisie, après la même pause que la recherche, une rangée de
  suggestions sous le champ : d'abord les recherches récentes qui commencent pareil (avec un
  pictogramme d'historique, annoncées « recherche récente »), puis celles de YouTube Music
  (`GET /v1/search/suggestions`, sans compte, ADR 0010), 10 au plus, sans doublon ni le texte
  déjà saisi. Une suggestion touchée est cherchée et rejoint les recherches récentes. Sans
  réseau, les recherches récentes restent suggérées. Recette :
  [REC-SEARCH-005](recette/search.md).
- **US-SEARCH-03** : quand le catalogue est hors d'atteinte, la recherche parcourt ce qui est
  gardé sur l'appareil : titres téléchargés d'abord, puis titres aimés, playlists, albums et
  artistes enregistrés, sans tenir compte de la casse ni des accents, chaque mot dans le titre
  ou les crédits, avec les mêmes filtres. Les résultats encore frais d'une recherche récente
  (US-SEARCH-01) passent avant. Mention « seuls votre bibliothèque et vos téléchargements
  sont parcourus » et nombre « sur cet appareil », annoncé au lecteur d'écran ; une playlist
  ouvre sa page de la bibliothèque. De retour en ligne, la recherche repart d'elle-même vers
  le catalogue. Recette : [REC-SEARCH-004](recette/search.md).

### LIBRARY — Bibliothèque et titres aimés

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-LIBRARY-01 | En tant qu'utilisateur, je veux retrouver ma bibliothèque (playlists, albums, artistes, titres aimés), afin d'accéder à ma musique | M | M | 0.4 |
| US-LIBRARY-02 | En tant qu'utilisateur, je veux aimer ou ne plus aimer un titre, synchronisé avec mon compte, afin de garder mes favoris partout | M | S | 0.4 |
| US-LIBRARY-03 | En tant qu'utilisateur, je veux ajouter ou retirer un album ou une playlist de ma bibliothèque, afin de l'organiser | M | S | 0.4 |
| US-LIBRARY-04 | En tant qu'utilisateur, je veux trier et filtrer ma bibliothèque, afin de m'y retrouver | S | S | 0.4 |
| US-LIBRARY-05 | En tant qu'utilisateur, je veux consulter la page d'un artiste et d'un album, afin d'explorer leur discographie | M | M | 0.4 |

Critères d'acceptation :

- **US-LIBRARY-01** : la page « Bibliothèque », ouverte depuis l'accueil, montre en onglets
  les playlists du compte (pochette, titre, nombre de titres, visibilité), albums, artistes
  et téléchargements. En tête des playlists, la playlist automatique « Titres aimés »
  (nombre de titres, « Playlist automatique ») réunit les titres aimés sur YouTube
  Music, du plus récent au plus ancien, lus par l'API YouTube Data v3 (`GET /v1/library`,
  ADR 0018 et 0031). Sa page se comporte comme celle d'une playlist : « Lire », « Aléatoire »,
  « Télécharger » ; un titre touché les lit depuis lui ; chacun peut être lu ensuite, ajouté
  à la file ou à une playlist, ou retiré des titres aimés. L'app la remplit : elle ne se
  renomme pas, ne se réordonne pas et ne se supprime pas. Ouvrir la page synchronise la bibliothèque ; « Synchroniser la bibliothèque »
  et le geste « tirer pour actualiser » aussi. Sous les onglets, l'état est affiché et
  annoncé au lecteur d'écran : synchronisation en cours, date de la dernière réussie, ou
  bibliothèque gardée depuis telle date faute de réseau. Une playlist touchée ouvre sa
  page avec US-PLAYLIST-06 ; les albums et artistes enregistrés ont leurs onglets
  (US-LIBRARY-03). Les titres aimés et ceux des playlists ouvrent leur album et leurs
  artistes comme ailleurs (US-LIBRARY-05) dès que YouTube Music les donne au serveur,
  au fil des synchronisations (ADR 0027). Recette :
  [REC-LIBRARY-005, 006, 023 et 024](recette/library.md).
  Sur un écran large, une barre latérale donne les pages de l'app et les playlists depuis toutes
  les pages du compte ([ADR 0038](adr/0038-ecrans-larges.md)). Recette :
  [REC-LIBRARY-025](recette/library.md).
- **US-LIBRARY-02** : appliqué immédiatement, même hors-ligne, puis envoyé au compte via
  l'outbox ; visible sur music.youtube.com une fois synchronisé. « J'aime » dans le lecteur
  plein écran, annoncé sélectionné quand le titre est aimé ; « Retirer des titres aimés »
  dans le menu de chaque titre aimé. Une synchronisation de la bibliothèque garde les notes
  pas encore envoyées. Recette : [REC-LIBRARY-009 et 010](recette/library.md).
- **US-LIBRARY-03** : « Enregistrer dans la bibliothèque », à côté de « Lire » sur la page
  d'un album et à côté du nom sur celle d'un artiste, l'enregistre tout de suite, même
  hors-ligne ; il devient alors « Retirer de la bibliothèque ». Comme les autres actions
  de page, il montre son texte quand l'écran a la place, son pictogramme seul sinon. Les onglets
  « Albums » et « Artistes » de la bibliothèque les listent du dernier enregistré au premier
  (pochette ou photo, titre, artistes d'un album) ; en toucher un ouvre sa page, son menu
  « ⋮ » propose « Retirer de la bibliothèque ». L'API YouTube Data n'exposant pas les albums
  et artistes enregistrés dans YouTube Music (ADR 0018), ils sont gardés dans l'espace du
  compte seulement, sans synchronisation avec le compte ni avec un autre appareil. Une
  playlist d'un autre compte ne s'enregistre pas encore : l'API ne le permet pas. Recette :
  [REC-LIBRARY-019 et 020](recette/library.md).
- **US-LIBRARY-04** : sous l'état de la synchronisation, « Filtrer la bibliothèque » ne garde,
  dans chaque onglet, que ce dont le titre ou l'artiste contient chacun des mots tapés, sans
  tenir compte des majuscules ni des accents ; le filtre vaut pour tous les onglets, et un
  onglet qu'il vide le dit (« Rien ne correspond à « … ». »). Le bouton « Trier », qui
  annonce l'ordre en cours, range chaque onglet à part : plus récents d'abord (par défaut),
  titre de A à Z, ou, pour les albums et les téléchargements, artiste de A à Z ; à titre égal,
  le plus récent d'abord. Les playlists créées sur l'appareil et pas encore envoyées restent
  en tête, après « Titres aimés », que le filtre traite par son nom. Tri et filtre sont
  gardés le temps de la session et oubliés au changement de compte. Recette :
  [REC-LIBRARY-021 et 022](recette/library.md).
- **US-LIBRARY-05** : un album ou un artiste des résultats de recherche ouvre sa page
  (`GET /v1/albums/{albumId}`, `GET /v1/artists/{artistId}`, sans compte, ADR 0010), dans la
  langue de l'app. Album : pochette, titre, artistes (chacun ouvre sa page), année et titres
  numérotés ; « Lire » lit l'album depuis le début, un titre touché le lit depuis lui ; chaque
  titre peut être lu ensuite ou ajouté à la file. Artiste : photo ronde à gauche et nom à
  droite, puis titres populaires (10 au plus), albums, singles et EP (50 au plus chacun) :
  4 éléments par section, puis « Tout afficher » ; enfin « À propos », la présentation sur
  4 lignes puis « Lire la suite », ses adresses web ouvertes dans le navigateur. Chaque
  section est annoncée comme titre. YouTube Music ne donne pas les styles musicaux d'un
  artiste : ils ne sont pas affichés.
  Partout où un titre apparaît (résultats, pages, file, mini-lecteur, lecteur plein écran),
  ses artistes et son album ouvrent leur page d'un clic sur leur nom ; le menu « ⋮ » d'un
  titre propose « Voir l'album » et « Voir l'artiste », que les lecteurs d'écran ont aussi en
  actions dans les lecteurs. Quand plusieurs artistes ont une page, une seule entrée
  « Voir les artistes » ouvre une fenêtre qui les liste, une ligne chacun avec sa photo
  ronde et son nom ; toucher une ligne ouvre sa page. Les 10 dernières pages ouvertes sont gardées dans l'espace du
  compte (ADR 0017) : affichées tout de suite, redemandées après une heure et remplacées
  seulement si elles ont changé, affichées aussi sans réseau. Sans page gardée ni réseau, un
  message clair et « Réessayer » ; une page inconnue de YouTube Music ou une adresse invalide
  affiche « Cette page n'existe plus sur YouTube Music. », sans nouvel essai. Les pages sont
  réservées aux comptes connectés. Recette : [REC-LIBRARY-001 à 004](recette/library.md).

### PLAYLIST — Playlists

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-PLAYLIST-01 | En tant qu'utilisateur, je veux créer une playlist (nom, description, visibilité), afin de regrouper des titres | M | S | 0.4 |
| US-PLAYLIST-02 | En tant qu'utilisateur, je veux ajouter un titre à une playlist depuis n'importe où, afin de l'enrichir sans changer d'écran | M | S | 0.4 |
| US-PLAYLIST-03 | En tant qu'utilisateur, je veux retirer et réordonner les titres d'une playlist, afin de la soigner | M | M | 0.4 |
| US-PLAYLIST-04 | En tant qu'utilisateur, je veux renommer ou supprimer une playlist, avec confirmation, afin de la gérer | M | S | 0.4 |
| US-PLAYLIST-05 | En tant qu'utilisateur hors-ligne, je veux modifier mes playlists et les voir synchronisées au retour du réseau, sans perte, afin de ne pas dépendre du réseau | M | M | 0.4 |
| US-PLAYLIST-06 | En tant qu'utilisateur, je veux ouvrir une playlist de ma bibliothèque, voir ses titres et la lire, afin d'écouter ma musique organisée | M | M | 0.4 |

Critères d'acceptation :

- **US-PLAYLIST-06** : prérequis des US-PLAYLIST-02 à 05, donc la première de l'epic à
  réaliser. Une playlist touchée dans la bibliothèque ouvre sa page : pochette, titre,
  visibilité, nombre de titres et titres dans l'ordre de la playlist, lus par l'API YouTube
  Data v3 (`playlistItems.list`, avec le compte, ADR 0018) ; les vidéos supprimées ou
  privées sont omises. « Lire » lit la playlist depuis le début, ou dans un ordre mélangé si
  « Aléatoire » est activé : un interrupteur, qui ne lance rien, gardé pour chaque playlist (et pour
  les titres aimés) dans l'espace chiffré du compte ; un titre touché la lit depuis lui ; chaque titre peut être lu ensuite ou ajouté
  à la file, et ses artistes ouvrent leur page quand ils sont connus. Ouvrir la page la
  synchronise si elle ne l'a pas été depuis 24 heures ; son bouton, le geste « tirer pour
  actualiser » et l'envoi d'une modification la synchronisent toujours (ADR 0025). Chaque playlist ouverte est
  gardée dans la base chiffrée de l'espace du compte : affichée tout de suite, y compris
  sans réseau, avec la date de sa dernière synchronisation ; jamais ouverte sur cet appareil
  et sans réseau, un message clair et « Réessayer ». Une playlist supprimée du compte
  affiche « Cette playlist n'existe plus. » et disparaît de la bibliothèque à la synchronisation
  suivante. Page réservée aux comptes connectés. Recette :
  [REC-LIBRARY-007 et 008](recette/library.md).
- **US-PLAYLIST-01** : « Créer une playlist » dans la barre de la bibliothèque, « + » quand
  la place manque, ouvre une boîte de dialogue qu'un clic ou un toucher en dehors, « Fermer »
  ou Échap ferment sans rien créer. Le formulaire, partagé avec US-PLAYLIST-04, demande le nom
  (1 à 150 caractères), une description (5 000 au plus), sans balise HTML, la visibilité
  dans une liste (privée par défaut ; ce qu'elle permet est écrit dessous) et une image
  facultative : le crayon posé sur l'aperçu en choisit une, que l'app propose de recadrer en
  carré (déplacer, zoomer), la poubelle la retire. L'image envoyée est un JPEG sans
  métadonnées. Le bouton « Créer la playlist » reste en vue pendant que les champs défilent. La playlist est gardée sur l'appareil, même hors-ligne : en tête de la
  bibliothèque, « Pas encore synchronisée », puis envoyée une seule fois au compte, même
  rejouée (ADR 0022). Une image refusée par YouTube n'empêche pas la création ; l'image
  choisie reste montrée sur l'appareil, dans la bibliothèque et sur la page de la playlist. Recette :
  [REC-LIBRARY-011 et 012](recette/library.md).
- **US-PLAYLIST-02** : « Ajouter à une playlist » dans le menu de chaque titre (recherche,
  album, artiste, titres aimés, playlist, file d'attente) et dans le lecteur plein écran
  ouvre la liste des playlists du compte ; en toucher une y ajoute le titre à la fin, tout de
  suite sur l'appareil, même hors-ligne, puis sur le compte. Un titre déjà présent n'est pas
  ajouté deux fois, et l'app le dit quand elle le sait (ADR 0024). Recette :
  [REC-LIBRARY-015](recette/library.md).
- **US-PLAYLIST-03** : sur la page d'une playlist du compte, le menu de chaque titre le monte,
  le descend ou le retire de la playlist. « Modifier les titres » ouvre un mode édition : une
  case à cocher devant chaque titre (aussi au clic sur la ligne, ou Ctrl et une flèche), une
  corbeille avec confirmation et une poignée derrière. Glisser un titre choisi emmène toute la
  sélection. Une barre au bas de la page valide, annule ou supprime la sélection ; son menu
  l'aime, ne l'aime plus, l'ajoute à une ou plusieurs playlists ou la déplace sans la glisser.
  Rien ne change dans la playlist avant « Valider » ; aimer et ajouter ailleurs s'appliquent
  tout de suite. Le changement est montré tout de suite, même hors-ligne, puis envoyé au compte. Une place est dite par rapport à un autre titre, pour
  rester juste si la playlist a changé ailleurs. Les copies d'un même titre se retirent et se
  déplacent séparément (ADR 0025). Recette :
  [REC-LIBRARY-016](recette/library.md).
- **US-PLAYLIST-04** : sur la page d'une playlist du compte, « Modifier » est un crayon à côté de
  son nom, et « Supprimer » un bouton parmi ceux de la page (pictogramme et texte, ou pictogramme
  seul sur petit écran et dans la colonne d'un écran large).
  « Modifier » ouvre le formulaire de US-PLAYLIST-01, rempli : nom, description, visibilité,
  image. « Supprimer » demande confirmation en nommant la playlist, puis revient à la
  bibliothèque. Les deux s'appliquent tout de suite sur l'appareil, même hors-ligne, puis sont
  envoyés au compte ; une synchronisation ne les annule pas en attendant (ADR 0023). Recette :
  [REC-LIBRARY-013 et 014](recette/library.md).
- **US-PLAYLIST-05** : synchronisation par opérations (ajout, retrait, déplacement) ; en cas
  de conflit l'utilisateur est prévenu, jamais de perte silencieuse. Création, nom,
  description, visibilité, image, suppression, ajout, retrait et déplacement de titres
  s'appliquent tout de suite sur l'appareil et attendent le réseau dans la file d'envoi, dans
  l'ordre (ADR 0019, 0022 à 0025) ; une modification refusée est montrée en échec dans
  « Modifications à synchroniser » (US-OFFLINE-06). Recette :
  [REC-OFFLINE-002](recette/offline.md).

### HOME — Découverte

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-HOME-01 | En tant qu'utilisateur, je veux un accueil avec mes recommandations et mes écoutes récentes, afin de lancer de la musique en un geste | S | M | 1.1 |
| US-HOME-02 | En tant qu'utilisateur, je veux lancer une radio à partir d'un titre ou d'un artiste, afin de découvrir des titres proches | S | S | 1.1 |
| US-HOME-03 | En tant qu'utilisateur, je veux parcourir les ambiances et genres, afin de trouver de la musique selon le moment | C | S | 1.1 |
| US-HOME-04 | En tant qu'utilisateur, je veux être averti des nouvelles sorties des artistes que j'ai enregistrés, afin de ne pas les manquer | S | M | 1.1 |

Critères d'acceptation :

- **US-HOME-01** : hors-ligne, l'accueil affiche la dernière version en cache, datée.
- **US-HOME-02** : « Lancer la radio » est dans le menu de chaque titre et sur la page d'un
  artiste. La radio, 50 titres au plus et chacun une fois, remplace la file ; celle d'un titre
  commence par lui. La musique en cours continue tant que la radio n'est pas prête, et si elle
  échoue. Hors-ligne, un message dit qu'il faut une connexion ; les titres de la radio, une fois
  dans la file, suivent les mêmes règles que les autres. Recette :
  [REC-HOME-001](recette/home.md).
- **US-HOME-04** : notifications désactivées tant que l'utilisateur ne les a pas demandées.
  Artistes enregistrés dans la bibliothèque par défaut ; ceux des playlists en option. L'app
  vérifie elle-même, environ une fois par jour, et compare avec ce qu'elle a déjà vu : le
  serveur ne garde pas la liste des artistes. Une seule notification regroupe les sorties
  d'une vérification, jamais deux fois la même ; la toucher ouvre l'album, ou la liste s'il y
  en a plusieurs. La première vérification n'annonce rien. Une liste des sorties récentes
  reste consultable dans l'app, y compris là où les notifications n'existent pas ou sont
  refusées. Sur iOS, le système choisit le moment de la vérification.

### LYRICS — Paroles

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-LYRICS-01 | En tant qu'auditeur, je veux voir les paroles du titre en cours, afin de chanter ou de comprendre | S | S | 1.1 |
| US-LYRICS-02 | En tant qu'auditeur, je veux des paroles synchronisées qui défilent avec la musique et me placer sur une ligne en la touchant, afin de suivre le texte | S | M | 1.1 |
| US-LYRICS-03 | En tant qu'auditeur hors-ligne, je veux les paroles des titres téléchargés, afin de les avoir partout | S | S | 1.1 |

Critères d'acceptation :

- **US-LYRICS-01** : « Paroles », à côté de la file dans le lecteur plein écran, ouvre les
  paroles dans le même panneau : un seul des deux est ouvert, et il le reste d'une visite à
  l'autre. Le texte suit le titre en cours, couplet par couplet quand YouTube Music les
  sépare, et finit par la mention de sa source. Si YouTube Music n'a pas les paroles, le
  serveur les cherche dans LRCLIB, et n'accepte que celles du même titre, du même artiste et de
  la même durée ([ADR 0039](adr/0039-paroles-lrclib-en-repli.md)). Un titre sans paroles le dit ; un échec en
  donne la raison et propose de réessayer. Rien n'est demandé tant que le panneau est fermé.
  Recette [REC-LYRICS-001](recette/lyrics.md).
- **US-LYRICS-02** : défilement automatique désactivable et respectueux de la réduction des
  animations ; lecture d'écran des lignes sans annonces répétées à chaque changement de ligne.
  La ligne chantée ressort, en gras, et reste en vue ; toucher une ligne y place la lecture.
  Faire défiler soi-même suspend le suivi quelques secondes ; « Suivre la musique » le coupe,
  choix gardé sur l'appareil. Avec un lecteur d'écran, rien ne défile seul. Des paroles sans
  minutage sont cherchées minutées dans LRCLIB ; à défaut, elles restent un texte fixe.
  Recette [REC-LYRICS-002](recette/lyrics.md).
- **US-LYRICS-03** : les paroles d'un titre sont gardées avec son téléchargement, dans la base
  chiffrée du compte, et s'affichent sans réseau ; elles partent avec lui. Les titres déjà
  téléchargés reçoivent les leurs à la connexion suivante. « Télécharger les paroles avec les
  titres », activé par défaut, permet de s'en passer : les paroles déjà gardées le restent. Un
  titre sans paroles est vérifié à nouveau après 30 jours. Un serveur privé garde aussi les
  paroles minutées dans le dossier de son cache audio
  ([ADR 0040](adr/0040-paroles-gardees-avec-la-musique.md)).
  Recette [REC-LYRICS-003](recette/lyrics.md).

### VIDEO — Clips

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-VIDEO-01 | En tant qu'auditeur, je veux basculer entre l'audio et le clip d'un titre sans perdre ma position, afin de regarder le clip quand je veux | C | M | 1.2 |
| US-VIDEO-02 | En tant que spectateur, je veux le plein écran et l'image dans l'image, afin de regarder confortablement | C | M | 1.2 |

## 3. User stories, partie données

Même format que [§2](#2-user-stories-partie-écoute).

### OFFLINE — Hors-ligne et téléchargements

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-OFFLINE-01 | En tant qu'utilisateur sans réseau, je veux consulter ma bibliothèque et mes playlists telles qu'à la dernière synchronisation, afin de rester autonome | M | M | 0.4 |
| US-OFFLINE-02 | En tant qu'utilisateur, je veux télécharger un titre, un album ou une playlist, afin de l'écouter sans réseau | M | L | 0.5 |
| US-OFFLINE-03 | En tant qu'utilisateur au forfait limité, je veux télécharger en Wi-Fi uniquement et choisir la qualité, afin de maîtriser mes données | M | S | 0.5 |
| US-OFFLINE-04 | En tant qu'utilisateur, je veux voir l'espace occupé, fixer un quota et supprimer des téléchargements, afin de gérer mon stockage | S | M | 0.5 |
| US-OFFLINE-05 | En tant qu'utilisateur, je veux savoir clairement que je suis hors connexion et ce qui est indisponible, afin de ne pas être surpris | M | S | 0.4 |
| US-OFFLINE-06 | En tant qu'utilisateur, je veux voir les modifications en attente d'envoi et celles en échec, afin de savoir ce qui est synchronisé | S | S | 0.4 |

Critères d'acceptation :

- **US-OFFLINE-01** : la bibliothèque est gardée dans la base chiffrée de l'espace du
  compte et toujours lue sur l'appareil ; une synchronisation la remplace en une fois, un
  échec ne change rien. Sans réseau, elle reste affichée avec la date de sa dernière
  synchronisation ; jamais synchronisée sur cet appareil, un message clair et
  « Réessayer » (`REC-LIBRARY-006`). Contenu des playlists : gardé à l'ouverture de leur
  page (US-PLAYLIST-06). Les pochettes déjà affichées sur l'appareil restent visibles
  sans réseau, app relancée comprise ; elles sont effacées à la déconnexion et au
  changement de compte (ADR 0026, `REC-OFFLINE-007`).
- **US-OFFLINE-02** : téléchargement uniquement en ligne, avec reprise après coupure ; fichiers
  chiffrés, lisibles uniquement par l'app, exclus des sauvegardes cloud ; aucune URL de flux
  conservée ; non disponible sur le web, ce que l'interface explique (`REC-OFFLINE-001`).
  « Télécharger » est dans le menu de chaque titre et sur la page d'un album ou d'une
  playlist ; il devient « Annuler le téléchargement », avec l'avancement, puis « Supprimer
  le téléchargement » (confirmé pour un album ou une playlist). Chaque titre montre son
  état (en attente, part reçue, téléchargé, échec), nommé pour les lecteurs d'écran.
  L'onglet « Téléchargements » de la bibliothèque les réunit, avec tri et filtre. Un titre
  téléchargé se lit toujours depuis l'appareil. Les téléchargements survivent à la
  déconnexion, invisibles des autres comptes (ADR 0028, `REC-OFFLINE-005`). Sur Android,
  iOS et Windows, une notification suit l'avancement du lot (nombre de titres, pour cent,
  puis échecs), sans nommer de titre ; la toucher ouvre la page des téléchargements : en
  cours, en échec, téléchargés (ADR 0030, `REC-OFFLINE-009`).
- **US-OFFLINE-03** : section « Téléchargements » des réglages, pour tout l'appareil.
  « Télécharger en Wi-Fi uniquement », activé par défaut sur Android et iOS : en données
  mobiles, les téléchargements, en cours compris, attendent le Wi-Fi et reprennent seuls à
  son retour, app fermée comprise ; le choix n'est pas proposé sur desktop, où le système ne
  distingue pas les réseaux. « Qualité des téléchargements » (basse, normale, haute ; haute
  par défaut) vaut sur tout réseau, pour les téléchargements suivants. Section absente sur
  le web (ADR 0029, `REC-OFFLINE-008`).
- **US-OFFLINE-04** : dans la section « Téléchargements » des réglages, « Espace occupé par
  les téléchargements » (« 1,2 Go utilisés sur 5 Go ») ouvre leur page, et « Limite de
  stockage » propose sans limite (par défaut), 1, 2, 5, 10 ou 20 Go, pour les
  téléchargements de chaque compte. Limite atteinte, un nouveau titre remplace les moins
  récemment écoutés, jamais ceux du même lot ; ce qui ne tient pas est refusé et expliqué.
  Baisser la limite sous l'espace occupé demande confirmation, avec le nombre de titres à
  supprimer. La page des téléchargements montre l'espace occupé et « Supprimer tous les
  téléchargements », confirmé ; titre par titre ou par playlist : US-OFFLINE-02 (ADR 0032,
  `REC-OFFLINE-010`).
- **US-OFFLINE-05** : bandeau persistant icône + texte, annoncé au lecteur d'écran à chaque
  changement ; contenu indisponible désactivé **et** expliqué (`REC-OFFLINE-004`). Hors
  connexion = pas de réseau, ou serveur qui ne répond pas à sa sonde (ADR 0020). Le bandeau
  « Hors connexion. Seul le contenu gardé sur cet appareil est disponible. » s'affiche
  au-dessus du mini-lecteur sur toutes les pages du compte ; « De nouveau en ligne » est
  annoncé au retour, et les modifications en attente partent aussitôt. Recette :
  [REC-OFFLINE-004](recette/offline.md).
- **US-OFFLINE-06** : au-dessus du mini-lecteur, « N modifications en attente » quand elles
  attendent faute de serveur ou après un essai manqué, « N modifications non
  synchronisées » dès qu'une est refusée (jamais pendant un envoi ordinaire) ; le toucher
  ouvre « Modifications à synchroniser » : chaque modification décrite (« Aimer « titre » »),
  son état (en attente, prochain essai à telle heure, refusée) ; une modification refusée
  peut être réessayée ou oubliée, la bibliothèque reprenant alors la version du compte.
  Page réservée aux comptes connectés. Recette : [REC-OFFLINE-006](recette/offline.md).

### STATS — Historique, statistiques et rétrospective

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-STATS-01 | En tant qu'utilisateur, je veux que mes écoutes faites dans l'app comptent dans mon historique YouTube, afin que mes recommandations et mon Recap restent justes | W | M | — |
| US-STATS-02 | En tant qu'utilisateur, je veux que mon historique d'écoute soit enregistré sur mon appareil, afin de calculer mes statistiques | M | M | 0.6 |
| US-STATS-03 | En tant qu'utilisateur, je veux voir mes minutes écoutées, mon top 5 artistes et mon top 5 titres de l'année, afin de connaître mes habitudes | M | M | 0.6 |
| US-STATS-04 | En tant qu'utilisateur, je veux une rétrospective « Mon année en musique » en cartes successives, afin de revivre mon année | M | L | 0.6 |
| US-STATS-05 | En tant qu'utilisateur, je veux partager une image de ma rétrospective sans mon nom ni ma photo, afin de la montrer sans m'exposer | S | M | 1.1 |
| US-STATS-06 | En tant qu'utilisateur, je veux consulter les statistiques des années précédentes conservées, afin de comparer | S | S | 0.6 |

Critères d'acceptation :

- **US-STATS-01** : exclue de cette version, car aucune API officielle n'écrit dans l'historique
  YouTube ([ADR 0018](adr/0018-bibliotheque-par-l-api-youtube-data.md)). Si une voie s'ouvre :
  seules les écoutes qualifiées (≥ 30 s ou titre entier) seraient envoyées, via l'outbox
  (hors-ligne → au retour du réseau), avec un réglage pour l'arrêter (`REC-STATS-001`,
  `REC-STATS-002`, `REC-STATS-003`, `REC-STATS-005`).
- **US-STATS-02** : chaque titre écouté au moins une seconde est enregistré dans la base
  chiffrée du compte : titre, artistes, début, heure locale, temps réellement entendu (sans
  les pauses, les sauts ni les attentes du réseau ; arrière-plan compris) ; ni appareil, ni
  lieu, ni compte. Un titre répété compte à chaque passage. Une app tuée ou une déconnexion perd
  10 secondes au plus. Année en cours et précédente gardées, le reste supprimé au lancement. Fonctionne
  hors-ligne ; rien sur le web (ADR 0034).
- **US-STATS-03** : règles de calcul de [stats.md](conventions/stats.md) ; calcul sur
  l'appareil, hors-ligne ; chaque graphique a une alternative textuelle (`REC-STATS-004`).
  Page ouverte par un bouton tout en bas des
  paramètres, et nulle part ailleurs ; à jour pendant l'écoute ; elle indique depuis quand
  l'historique est connu et si l'enregistrement est arrêté.
- **US-STATS-06** : la page des statistiques propose les années gardées dès qu'il y en a une
  autre que celle en cours (`REC-STATS-007`).
- **US-STATS-04** : disponible dès le 1er décembre pour l'année en cours ; générée depuis les
  seules données locales, hors-ligne compris ; réservée au compte concerné connecté ;
  défilement manuel, animations désactivables ; données incomplètes signalées
  (`REC-STATS-006`). Quatre cartes : minutes, top artistes, top titres, récapitulatif, avec
  photos des artistes et pochettes, une couleur par carte et des éléments animés à leur arrivée.
  Ouverte depuis la page des statistiques seulement.
- **US-STATS-05** : image créée sur l'appareil, au format story (9:16) ou carré, avec aperçu
  avant tout envoi. Deux actions : l'enregistrer sur l'appareil, ou ouvrir le partage du
  système (Instagram, X, messageries selon les apps installées) ; là où ce partage n'existe
  pas, l'enregistrement suffit. Aucun SDK de réseau social ; ni nom, ni email, ni photo du
  compte, y compris dans les métadonnées de l'image.

### SYNC — Synchronisation entre appareils

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-SYNC-01 | En tant qu'utilisateur multi-appareils, je veux reprendre sur un appareil la lecture commencée sur un autre (titre, position, file), afin de continuer sans chercher | C | L | 1.2 |
| US-SYNC-02 | En tant qu'utilisateur multi-appareils, je veux piloter la lecture d'un appareil depuis un autre, afin de m'en servir comme télécommande | C | L | 1.2 |
| US-SYNC-03 | En tant qu'utilisateur multi-appareils, je veux retrouver mes statistiques sur tous mes appareils sans que le serveur sache qu'elles sont à moi, afin d'avoir des tops complets sans être pisté | C | L | 1.2 |
| US-SYNC-04 | En tant qu'utilisateur multi-appareils, je veux retrouver sur tous mes appareils ce que YouTube ne garde pas (albums et artistes enregistrés, images de playlists choisies dans l'app, réglages), afin d'avoir la même bibliothèque partout | C | L | 1.2 |

Critères d'acceptation :

- **US-SYNC-03** : opt-in, chiffrement de bout en bout, clé transférée par QR code ou clé de
  récupération, jamais par le serveur ; aucune requête du coffre ne porte le jeton Google
  (`REC-RGPD-004`).
- **US-SYNC-04** : même coffre chiffré et même activation que US-SYNC-03, avec un choix séparé
  des statistiques. Des changements faits hors-ligne sur deux appareils sont fusionnés sans
  perte ; un retrait l'est aussi. Les réglages liés à l'appareil (qualité audio, Wi-Fi
  uniquement, limite de stockage) et les téléchargements ne sont pas synchronisés.

### PRIVACY — Vie privée et droits RGPD

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-PRIVACY-01 | En tant qu'utilisateur, je veux comprendre à l'installation quelles données sont gardées et où, afin de consentir en connaissance de cause | M | S | 0.6 |
| US-PRIVACY-02 | En tant qu'utilisateur, je veux activer ou désactiver séparément le partage avec YouTube et l'enregistrement local, afin de choisir ce que je partage | M | S | 0.6 |
| US-PRIVACY-03 | En tant qu'utilisateur, je veux exporter mon historique et mes statistiques en JSON et CSV, afin d'en disposer librement | M | S | 1.0 |
| US-PRIVACY-04 | En tant qu'utilisateur, je veux supprimer une écoute, une année ou tout mon historique, afin d'exercer mon droit à l'effacement | M | S | 1.0 |
| US-PRIVACY-05 | En tant qu'utilisateur, je veux choisir la durée de conservation de mon historique, afin de limiter ce qui est gardé | M | S | 1.0 |
| US-PRIVACY-06 | En tant que visiteur, je veux lire la politique de confidentialité, les mentions légales et la déclaration d'accessibilité sans me connecter, afin de m'informer avant | M | S | 0.2 |
| US-PRIVACY-07 | En tant qu'utilisateur, je veux voir et supprimer les espaces d'autres sessions présents sur l'appareil, afin de libérer de la place | S | S | 1.0 |

Critères d'acceptation :

- **US-PRIVACY-01** : à la première ouverture de son espace, chaque compte apprend ce qui est
  gardé sur l'appareil et choisit d'avoir ou non un historique d'écoute ; rien n'est enregistré
  avant sa réponse, et refuser est aussi simple qu'accepter (`REC-RGPD-006`,
  [ADR 0035](adr/0035-accord-pour-l-historique-d-ecoute.md)).
- **US-PRIVACY-02** : réglage par compte dans les paramètres ; l'arrêt est immédiat et propose
  de supprimer l'existant (`REC-RGPD-006`). Seul l'enregistrement local a un réglage :
  rien n'est envoyé à YouTube (US-STATS-01, exclue de cette version).
- **US-PRIVACY-03** : action des paramètres, que l'enregistrement soit actif ou arrêté ; trois
  fichiers au choix : tout en JSON, l'historique en CSV, les statistiques en CSV. Hors-ligne
  compris, là où l'utilisateur le décide ; il est prévenu avant que le fichier n'est pas
  chiffré. Rien sur le web, où aucun historique n'existe
  ([ADR 0037](adr/0037-export-des-donnees-d-ecoute.md), `REC-RGPD-001`).
- **US-PRIVACY-04** : la page « Mes écoutes », ouverte depuis les paramètres, montre les écoutes de
  chaque année gardée et en supprime une, ou toute l'année ; « Supprimer l'historique enregistré »
  efface tout, sans arrêter l'enregistrement. Chaque suppression est confirmée, définitive, et
  possible hors connexion. Une écoute en cours supprimée ne revient pas : le reste du titre
  n'est pas compté (`REC-RGPD-002`).
- **US-PRIVACY-05** : réglage par compte dans les paramètres : l'année civile en cours seulement,
  avec la précédente (par défaut), ou avec les quatre précédentes. Une durée plus courte est
  confirmée, puis supprime aussitôt les années en trop ; ensuite, la purge a lieu à chaque
  ouverture de l'espace, que l'enregistrement soit actif ou arrêté (`REC-RGPD-003`).
- **US-PRIVACY-06** : `REC-RGPD-005` ; textes en langage clair, en français et en anglais.
- **US-PRIVACY-07** : les paramètres montrent chaque espace d'une autre session, sans dire de qui :
  date de dernière utilisation, taille, suppression après confirmation. Celui du compte connecté
  n'y figure pas et ne peut pas y être supprimé. Un espace qui n'a pas été rouvert pendant 1, 2
  ou 5 ans, selon la durée de conservation choisie par son compte, est supprimé en entier à
  l'ouverture de l'app par un autre compte (`REC-RGPD-007`,
  [ADR 0006](adr/0006-espaces-locaux-chiffres-par-compte.md)).

### SETTINGS — Réglages et personnalisation

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-SETTINGS-01 | En tant qu'utilisateur, je veux que l'app soit dans la langue de mon système, ou en choisir une, afin de la comprendre | M | S | 0.1 / 0.3 |
| US-SETTINGS-02 | En tant qu'utilisateur, je veux choisir le thème clair, sombre, système ou contraste élevé, afin d'être à l'aise visuellement | M | S | 0.3 |
| US-SETTINGS-03 | En tant qu'utilisateur, je veux réduire les animations indépendamment du système, afin d'éviter l'inconfort | S | S | 0.3 |

Critères d'acceptation :

- **US-SETTINGS-01** : la détection de la langue système est livrée (0.1) ; le choix manuel
  persistant arrive en 0.3 (`REC-I18N-001`, [REC-I18N-002](recette/settings.md)) : page
  Paramètres (route `/settings`, protégée) ouverte depuis l'accueil, « Langue du système » par
  défaut, chaque langue écrite dans sa propre langue, appliquée tout de suite et dès le
  premier écran au lancement suivant, y compris la connexion et les contrôles du système.
- **US-SETTINGS-02** : thème appliqué tout de suite ; « Système » par défaut ; le contraste
  élevé (≥ 7:1, clair ou sombre comme le système) est aussi pris quand le système le demande.
  Recette : [REC-SETTINGS-001](recette/settings.md).
- **US-SETTINGS-03** : réduit les animations du design system et les changements de page ;
  la réduction demandée par le système l'emporte toujours. Recette :
  [REC-SETTINGS-002](recette/settings.md).
- Les trois réglages valent pour l'appareil, tous comptes confondus, et sont lus avant la
  première image ([ADR 0014](adr/0014-reglages-d-affichage-de-l-appareil.md)).

### A11Y — Accessibilité (stories transverses)

Ces stories s'appliquent à **chaque** epic ; elles sont vérifiées par les tests d'accessibilité
de chaque page et par un audit manuel avant 1.0 ([§6](#6-contraintes)).

| ID | Story | Prio |
|---|---|---|
| US-A11Y-01 | En tant qu'utilisatrice de lecteur d'écran, je veux que chaque élément ait un nom clair et que les changements d'état soient annoncés, afin d'utiliser l'app sans voir l'écran | M |
| US-A11Y-02 | En tant qu'utilisateur de clavier, je veux atteindre et activer chaque fonction au clavier, avec un focus visible, afin de ne pas dépendre de la souris | M |
| US-A11Y-03 | En tant qu'utilisatrice malvoyante, je veux agrandir le texte à 200 % sans perte d'information, afin de lire confortablement | M |
| US-A11Y-04 | En tant qu'utilisateur ayant des difficultés motrices, je veux des cibles d'au moins 48 dp et des alternatives aux gestes complexes, afin de toucher sans erreur | M |

## 4. Priorisation et jalons

### 4.1 Méthode

**MoSCoW**, appliquée à chaque story selon trois questions, dans l'ordre :

1. **La story est-elle exigée par une règle non négociable** (connexion obligatoire,
   hors-ligne, vie privée, accessibilité) ? → **M**.
2. **Sans elle, le produit répond-il encore aux objectifs O1 à O7** ([§1](#1-contexte-et-besoins)) ?
   Non → **M** ; oui mais l'expérience « type Spotify » en souffre nettement → **S**.
3. **Valeur / coût** : forte valeur et taille S ou M → **S** ; valeur d'agrément ou taille L
   avec dépendance technique risquée → **C**. Hors périmètre ou contraire aux CGU → **W**.

Le **MVP (version 1.0)** contient toutes les stories **M**. Les stories **S** et **C** suivent
par ordre de valeur, sans jamais bloquer une version.

### 4.2 Dépendances qui imposent l'ordre

```text
Socle (0.1) ─► Connexion (0.2) ─► Lecture + recherche (0.3)
                                       │
                                       ▼
                 Base locale + outbox + bibliothèque (0.4)
                       │                         │
                       ▼                         ▼
             Téléchargements (0.5)     Historique + statistiques (0.6)
                       └──────────┬──────────────┘
                                  ▼
                   Vie privée, recette complète, audit (1.0 = MVP)
```

- La **connexion** précède tout écran de contenu (règle 9).
- La **base locale et l'outbox** précèdent les écritures (likes, playlists), qui doivent
  marcher hors-ligne dès leur première version.
- L'**historique** dépend du lecteur, qui mesure le temps réellement écouté.

### 4.3 Versions

| Version | Thème | Contenu (stories **M** sauf mention) | Statut |
|---|---|---|---|
| 0.1 | Socle | projet Flutter et serveur, design system, détection de langue, CI, hooks | livrée |
| 0.2 | Connexion | US-AUTH-01 à 07, US-PRIVACY-06 | livrée |
| 0.3 | Écouter | US-PLAYER-01 à 06, 09 et 10, US-QUEUE-01 à 04 et 06, US-SEARCH-01 et 02, US-SETTINGS-01 à 03 | livrée (0.5.0) |
| 0.4 | Ma bibliothèque | US-LIBRARY-*, US-PLAYLIST-*, US-OFFLINE-01, 05, 06 | livrée (0.5.0) |
| 0.5 | Hors-ligne complet | US-OFFLINE-02 à 04, US-SEARCH-03, US-PLAYER-11 (**S**) | livrée |
| 0.6 | Mes statistiques | US-STATS-02 à 04 et 06, US-PRIVACY-01 et 02 | livrée |
| **1.0** | **MVP** | US-PRIVACY-03 à 05 et 07, audit accessibilité, recette complète sur les 6 plateformes | à faire |
| 1.1 | Découvrir | US-HOME-*, US-LYRICS-*, US-QUEUE-05, US-STATS-05, US-PLAYER-07 et 12 (**S/C**) | à faire |
| 1.2 | Multi-appareils | US-SYNC-*, US-VIDEO-*, US-PLAYER-08 et 13 (**C**) | à faire |

Chaque version suit le flux Gitflow `release/X.Y.Z` ([git.md](conventions/git.md)).

### 4.4 Synthèse MoSCoW

| Priorité | Stories |
|---|---|
| **M** | AUTH 01-03, 05-07 · PLAYER 01-04 · QUEUE 01-04 · SEARCH 01, 03 · LIBRARY 01-03, 05 · PLAYLIST 01-06 · OFFLINE 01-03, 05 · STATS 02-04 · PRIVACY 01-06 · SETTINGS 01-02 · A11Y 01-04 |
| **S** | AUTH 04 · PLAYER 05-06, 09-11 · QUEUE 05-06 · SEARCH 02 · LIBRARY 04 · HOME 01-02, 04 · LYRICS 01-03 · OFFLINE 04, 06 · STATS 05-06 · PRIVACY 07 · SETTINGS 03 |
| **C** | PLAYER 07-08, 12-13 · HOME 03 · VIDEO 01-02 · SYNC 01-04 |
| **W** | STATS 01 (envoi des écoutes à YouTube) ; mode invité ; export de fichiers audio ; podcasts ; mise en ligne de musique ; fonctions sociales ; Android Auto, CarPlay, montres ; Chromecast, AirPlay ; égaliseur |

Les stories **S** placées avant 1.0 (AUTH-04, PLAYER-05, 06, 09 et 10, QUEUE-06, SEARCH-02,
LIBRARY-04, PLAYER-11, OFFLINE-04 et 06, STATS-06, PRIVACY-07, SETTINGS-03) le sont parce qu'elles sont de petite
taille et touchent un écran développé dans la même version ; elles peuvent glisser en 1.1
sans bloquer la sortie.

### 4.5 Définition de « terminé »

Une story est terminée quand :

- ses critères d'acceptation et ses scénarios de recette passent ;
- la checklist de [CLAUDE.md](../CLAUDE.md) §7 est respectée (tests d'abord, métriques,
  accessibilité, i18n, hors-ligne, RGPD) ;
- la CI (`ci-ok`) est verte et la PR relue.

### 4.6 Critères de sortie d'une version

- Toutes les stories **M** de la version terminées ; scénarios de recette de la version
  exécutés sur au moins Android, iOS, Windows et le web (les six plateformes pour 1.0).
- Aucune anomalie bloquante ou majeure ouverte.
- `/security-review` passé sur les changements touchant auth, réseau ou stockage.
- Pour 1.0 : audit RGAA manuel des parcours principaux, registre RGPD à jour
  ([§6](#6-contraintes)).

## 5. Choix techniques et justifications

Chaque choix est justifié par un besoin de [§1](#1-contexte-et-besoins) ou une contrainte de
[§6](#6-contraintes). Une décision structurante nouvelle ou remise en cause fait l'objet d'un
ADR dans [docs/adr/](adr/).

### 5.1 Architecture d'ensemble

```text
┌──────────── Appareil ────────────┐          ┌──── Serveur (UE) ────┐
│ app/ Flutter                     │  HTTPS   │ server/ FastAPI      │
│  ├─ base locale chiffrée (drift) │◄────────►│  ├─ ytmusicapi        │──► YouTube Music
│  ├─ outbox (écritures différées) │ WebSocket│  ├─ yt-dlp (relais)   │──► flux googlevideo
│  ├─ statistiques (calcul local)  │          │  ├─ sync temps réel   │
│  └─ lecteur (just_audio)         │          │  └─ coffre chiffré    │
└──────────────────────────────────┘          └───────────────────────┘
```

| Décision | Justification | Alternatives écartées |
|---|---|---|
| **Monorepo** `app/` + `server/`, contrat = API `/v1` + schéma OpenAPI commité | un changement de contrat et ses deux côtés dans la même PR ; revue visible du contrat (BNF-11) | deux dépôts : synchronisation des versions et des PR plus lourde |
| **DDD**, features verticales, `Result` au lieu d'exceptions | domaine testable à 100 % sans framework ; source de données remplaçable (BNF-11, R1) | architecture en couches techniques : features couplées, tests plus lents |
| **Offline-first** : l'UI lit la base locale, le réseau la synchronise | O3 et BNF-05 ; interface instantanée, même avec un réseau lent | cache HTTP seul : pas d'écritures hors-ligne, états incohérents |
| **Flux audio résolus et relayés par le serveur** ([ADR 0011](adr/0011-lecture-relayee-par-le-serveur.md)) | YouTube n'autorise plus le téléchargement complet des flux sans « PO token » ni défi JavaScript : seul yt-dlp (Python + Deno) les lit en entier ; les URL googlevideo étant liées à l'IP qui les demande, le serveur relaie l'audio | résolution sur l'appareil (`youtube_explode_dart`) : coupée au premier Mo (essai du 10/12/2026) ; solveur JavaScript embarqué : flux sans URL |
| **Statistiques calculées sur l'appareil** | O6 : aucune donnée d'écoute identifiable hors de l'appareil | statistiques serveur : le serveur saurait à qui elles appartiennent |

### 5.2 Client

| Besoin | Choix | Justification | Alternatives écartées |
|---|---|---|---|
| Framework multiplateforme | **Flutter** (Dart 3) | une base de code et un rendu identique sur les 6 plateformes (O1) ; sémantique d'accessibilité testable (`meetsGuideline`) ; sealed classes et pattern matching pour le DDD | React Native : desktop et web moins mûrs ; Kotlin Multiplatform : UI à écrire par plateforme ; applications natives : 6 bases de code |
| État et injection | **Riverpod** (+ générateur) | dépendances surchargeables en test, sans `BuildContext` ; flux réactifs adaptés à une base locale qui émet des `Stream` | Bloc : plus verbeux ; Provider : dépend du contexte de widget |
| Navigation | **go_router** | garde centrale (`redirect`) pour la connexion obligatoire ; liens profonds et URL web | Navigator 2.0 brut : beaucoup de code ; auto_route : génération de code supplémentaire |
| Modèles immuables | **freezed** + json_serializable | égalité, copie et unions générées ; moins de code à la main, donc moins de bugs | écriture manuelle : répétitive et source d'erreurs |
| Base locale | **drift** (SQLite ; WASM sur le web ; SQLCipher sur natif) | requêtes typées et réactives ; migrations testables ; seule option mûre qui couvre le web et le chiffrement | Isar, Hive : maintenance incertaine ; sqflite : pas de web, pas de flux réactifs |
| Audio | **just_audio** + **audio_service** | lecture en arrière-plan, contrôles de l'écran verrouillé et des touches média sur toutes les plateformes (US-PLAYER-02) | audioplayers : pas d'intégration aux contrôles système |
| Résolution des flux | **yt-dlp** + Deno, sur le serveur (ADR 0011) | le plus maintenu et le seul à lire les flux en entier en 2026 ; résout les défis JavaScript de YouTube | youtube_explode_dart sur l'appareil : flux coupés au premier Mo |
| Clips vidéo | **media_kit** | lecture vidéo performante sur desktop et mobile, image dans l'image | video_player : desktop limité |
| HTTP | **dio** | intercepteurs pour l'authentification, les nouveaux essais et l'expurgation des journaux | `http` : pas d'intercepteurs |
| Téléchargements | **background_downloader** | reprise, arrière-plan, Wi-Fi uniquement (US-OFFLINE-02, 03) | téléchargement maison : fragile en arrière-plan |
| Enregistrement de fichiers | **file_picker** | fenêtre d'enregistrement du système sur les 5 plateformes natives, sans permission de stockage (ADR 0037) | `file_selector` : pas d'enregistrement sur mobile |
| Notifications | **flutter_local_notifications** | avancement des téléchargements sur Android, iOS et Windows (ADR 0030) | notifications de `background_downloader` : ni Windows ni toucher de groupe |
| Chiffrement | **cryptography** (AES-256-GCM, HKDF) | chiffrement authentifié des téléchargements et du coffre ; détection de fichier altéré | chiffrement sans authentification (CBC) : altération non détectée |
| Secrets | **flutter_secure_storage** | Keychain / Keystore (MASVS) | shared_preferences : stockage en clair, interdit |
| Connectivité | **connectivity_plus** + sonde du serveur | l'état du réseau ne garantit pas l'accès à Internet | connectivity_plus seul : faux « en ligne » sur un Wi-Fi captif |
| Pochettes | **cached_network_image** | cache disque persistant, pochettes visibles hors-ligne | cache mémoire : perdu au redémarrage |
| Traductions | **gen-l10n** + ARB + intl | outil officiel ; une langue = un fichier ; pluriels ICU | easy_localization : chaînes non typées |
| Qualité | **very_good_analysis**, `check_metrics.dart`, lefthook | règles strictes appliquées automatiquement, en local et en CI ([ADR 0002](adr/0002-ci-workflows-reutilisables.md)) | revue manuelle seule : non reproductible |

### 5.3 Serveur

| Besoin | Choix | Justification | Alternatives écartées |
|---|---|---|---|
| Accès à YouTube Music | **ytmusicapi** | bibliothèque la plus complète et la mieux maintenue : bibliothèque, playlists, likes, historique, paroles, recommandations | réimplémenter l'API interne en Dart : énorme et à maintenir seul ; API YouTube Data officielle : pas de bibliothèque musicale ni d'historique |
| Langage et framework | **Python 3.12+**, **FastAPI** | imposé par ytmusicapi ; validation Pydantic aux frontières ; schéma OpenAPI et WebSocket intégrés | Flask : pas de validation ni d'OpenAPI natifs ; Django : trop lourd pour une API sans état |
| Outils | **uv**, **ruff** (règles de sécurité Bandit), **mypy strict**, **pytest** | installation reproductible (`uv.lock`), lint et types stricts, symétriques de l'app | pip + requirements : pas de verrouillage complet |
| Authentification | **sans état** : jeton OAuth envoyé par le client à chaque requête | le serveur ne stocke aucun jeton ; une fuite du serveur n'expose aucun compte | session serveur : stockage de jetons à protéger |
| Synchronisation temps réel | **WebSocket** FastAPI, cloisonné par compte | US-SYNC-01 et 02 ; ytmusicapi ne fournit rien de tel | sondage HTTP : latence et charge |
| Coffre de statistiques | lots chiffrés côté client, indexés par un `VaultId` aléatoire | le serveur ne peut ni lire ni attribuer les statistiques (O6) | stockage en clair lié au compte : contraire à O6 |

### 5.4 Authentification

| Choix | Justification | Alternatives écartées |
|---|---|---|
| **OAuth 2.0 Google, flux « appareil »** (code saisi sur la page Google), client ID propre au projet | aucun mot de passe dans l'app ; Google interdit la connexion dans une WebView ; même parcours sur les 6 plateformes ; accessible (WCAG 3.3.8) | copie des cookies du navigateur : fragile, contraire aux CGU, risque de fuite ; WebView : bloquée par Google |
| **Espace local par compte**, identifiant = HMAC(sel de l'appareil, identifiant du compte) | données conservées à la déconnexion pour la rétrospective, mais cloisonnées et sans identité en clair | purge à la déconnexion : perte de l'historique ; base unique : fuite entre comptes |

### 5.5 Sources complémentaires

| Besoin | Choix | Justification |
|---|---|---|
| Paroles synchronisées | ytmusicapi (LyricFind) puis **LRCLIB** en repli | couverture maximale ; LRCLIB est ouvert et sans clé |
| Historique YouTube | aucun envoi | aucune API officielle ne l'écrit (ADR 0018) ; US-STATS-01 exclue de cette version |

### 5.6 Outillage du projet

| Besoin | Choix | Justification |
|---|---|---|
| Flux Git | **Gitflow**, Conventional Commits, SemVer commune | versions stables sur `main`, intégration continue sur `develop` ([git.md](conventions/git.md)) |
| CI/CD | **GitHub Actions** : `repo.yml` → workflows réutilisables, check unique `ci-ok` | ne lance que le projet modifié sans bloquer les PR ([ADR 0002](adr/0002-ci-workflows-reutilisables.md)) |
| Dépendances | Dependabot, osv-scanner, pip-audit, actions épinglées par SHA | OWASP A06 et A08 |
| Tests E2E | integration_test (web), patrol (mobile natif) | patrol pilote les dialogues système (autorisations, notifications) |

## 6. Contraintes

Chaque section résume l'exigence et renvoie au fichier de conventions qui la détaille et fait
foi.

### 6.1 RGPD et vie privée

Détail : [rgpd.md](conventions/rgpd.md), [stats.md](conventions/stats.md).

**Principe** : seul l'utilisateur peut relier ses données d'écoute à sa personne ; ni le
serveur, ni les mainteneurs, ni un tiers.

| Donnée | Finalité | Base légale | Lieu | Conservation |
|---|---|---|---|---|
| Jetons OAuth Google | accéder au compte YouTube Music | exécution du service demandé | appareil (stockage sécurisé) | jusqu'à la déconnexion |
| Historique d'écoute local | statistiques et rétrospective | exécution du service (fonction demandée ; données qui ne quittent pas l'appareil ; information à l'installation, désactivable) | appareil (base chiffrée) | année en cours + précédente par défaut (1, 2 ou 5 années civiles, celle en cours comprise) |
| Écoutes envoyées à YouTube | historique et recommandations du compte | exécution du service (comportement attendu d'un client YouTube Music ; désactivable) | Google | règles du compte Google |
| Bibliothèque et playlists en cache | consultation hors-ligne | exécution du service | appareil | tant que l'espace du compte existe |
| Coffre de statistiques (opt-in) | synchronisation entre appareils | consentement explicite | serveur, chiffré de bout en bout | même durée que l'historique ; supprimé après 2 ans d'inactivité |
| Journaux serveur | sécurité et diagnostic | intérêt légitime | serveur (UE) | 30 jours, IP tronquée, sans jeton ni identifiant |

Exigences :

- **Bases légales** : un réglage activé par défaut ne vaut pas consentement au sens du
  RGPD ; les deux usages activés par défaut reposent donc sur l'exécution du service, et seul
  le coffre (opt-in) repose sur le consentement. À valider lors de la rédaction du registre.
- **Minimisation** : une écoute ne contient ni appareil, ni localisation, ni IP, ni identifiant
  de compte ; aucun identifiant de compte en clair sur le disque.
- **Aucun traceur** : pas d'analytics, de publicité ni de SDK tiers ; rapports de crash opt-in
  et anonymes ; web sans ressource tierce ni cookie non essentiel.
- **Droits exercés dans l'app**, sans contacter personne : accès et portabilité (export JSON
  et CSV), effacement (une écoute, une année, tout), opposition (chaque réglage), information
  (politique de confidentialité publique, FR et EN).
- **Documentation** : registre des traitements et cartographie des données dans
  `docs/rgpd/`, mis à jour par toute PR qui ajoute ou déplace une donnée personnelle.
- **Limite assumée** : la protection entre comptes d'un même appareil est applicative ; une
  personne contrôlant totalement l'appareil déverrouillé pourrait extraire les clés.

### 6.2 Sécurité

Détail : [securite.md](conventions/securite.md), [auth.md](conventions/auth.md).
Référentiels : OWASP Top 10, OWASP MASVS L1 / MASTG (mobile), OWASP API Security Top 10
(serveur).

- **Contrôle d'accès** : garde centrale dans le routeur ; le serveur refuse toute requête sans
  jeton valide ; espaces locaux cloisonnés et chiffrés par compte.
- **Données au repos** : jetons en Keychain / Keystore ; base SQLCipher ; téléchargements
  AES-256-GCM, exclus des sauvegardes cloud.
- **Données en transit** : HTTPS uniquement, aucun trafic en clair hors de l'appareil (Android, iOS) ;
  liste blanche des hôtes appelés.
- **Entrées** : validées à la frontière (value objects côté app, Pydantic côté serveur), y
  compris les liens profonds et les opérations de l'outbox au moment du rejeu.
- **Journaux** : logger centralisé qui expurge jetons, emails et identifiants ; aucun `print`.
- **Serveur** : limitation de débit par client, CORS restreint, en-têtes de sécurité,
  WebSocket authentifié et cloisonné.
- **Chaîne d'approvisionnement** : dépendances verrouillées et auditées en CI, actions épinglées
  par SHA, builds signés, secrets uniquement dans GitHub Secrets.
- **Processus** : modélisation des menaces par feature dans son ADR ; `/security-review` avant
  toute PR touchant auth, réseau ou stockage.

### 6.3 Accessibilité

Détail : [accessibilite.md](conventions/accessibilite.md). Référentiel : **RGAA 4.1 /
WCAG 2.2 niveau AA**.

- Contraste ≥ 4,5:1 pour le texte, ≥ 3:1 pour le gros texte et les composants ; thèmes clair,
  sombre et contraste élevé conformes ; vérifié par test sur chaque paire de couleurs.
- Cibles tactiles ≥ 48×48 dp ; alternative à chaque geste complexe (glisser-déposer).
- Nom accessible sur chaque élément interactif ; changements d'état annoncés.
- Texte agrandi à 200 % sans perte ; navigation complète au clavier avec focus visible.
- Information jamais portée par la couleur seule ; animations réductibles ; aucun
  défilement automatique imposé (rétrospective, paroles).
- **Vérification** : 4 tests d'accessibilité Flutter sur chaque page, scénarios de recette au
  lecteur d'écran (TalkBack, VoiceOver, NVDA), audit manuel des parcours principaux avant 1.0
  et déclaration d'accessibilité publique.

### 6.4 Internationalisation

Détail : [i18n.md](conventions/i18n.md).

- Anglais (repli) et français ; langue du système détectée, choix manuel persistant ; ajout
  d'une langue par simple fichier ARB.
- Aucune chaîne visible en dur ; dates, durées et nombres formatés selon la langue ; mise en
  page compatible avec les langues de droite à gauche ; textes jusqu'à 40 % plus longs.

### 6.5 Hors-ligne

Détail : [offline.md](conventions/offline.md).

- Base locale = source de vérité de l'interface ; écritures différées par outbox, rejouées
  dans l'ordre et idempotentes ; conflits signalés, jamais de perte silencieuse.
- Session existante utilisable sans réseau ; contenu téléchargé lisible jusqu'à 30 jours sans
  validation en ligne de la session.
- Web : hors-ligne limité à la consultation (pas de téléchargement audio), annoncé à
  l'utilisateur.

### 6.6 Performance et compatibilité

Cibles : BNF-01 à BNF-04 de [§1](#1-contexte-et-besoins). Les listes longues sont
virtualisées, les pochettes mises en cache, les calculs de statistiques faits hors du fil
d'interface.

### 6.7 Qualité et méthode

Détail : [CLAUDE.md](../CLAUDE.md), [tests.md](conventions/tests.md),
[ci-cd.md](conventions/ci-cd.md), [git.md](conventions/git.md).

- TDD strict ; couverture ≥ 90 % (100 % pour le domaine et les cas d'usage).
- Fonctions ≤ 30 lignes, classes ≤ 200, fichiers ≤ 300, ≤ 4 paramètres positionnels,
  vérifiés automatiquement.
- Le domaine ne dépend d'aucun framework ; dépendances entre couches vérifiées par test.
- Composants d'interface réutilisables et documentés dans le design system.
- Cahier de recette : un scénario par comportement utilisateur, automatisé en E2E quand
  c'est possible.

### 6.8 Contraintes juridiques et de cadre

- **Cadre pédagogique** ; YouTube Music n'a pas d'API publique : l'accès passe par une
  bibliothèque non officielle, ce qui expose aux risques R1 à R3 ([§7](#7-risques-et-questions-ouvertes)).
- **Pas d'export de fichiers audio** : les téléchargements ne sont lisibles que par l'app.
- **Marques** : ni le nom, ni le logo, ni l'identité visuelle de YouTube ou de Spotify (pas de
  reprise de « Wrapped ») ; nom et visuels propres au projet.
- **Licences** : chaque dépendance a une licence compatible, vérifiée à son ajout.

## 7. Risques et questions ouvertes

Probabilité et impact : **F** (faible), **M** (moyen), **E** (élevé).

### 7.1 Risques

| ID | Risque | Prob. | Impact | Parade |
|---|---|---|---|---|
| R1 | YouTube modifie ses API internes et casse ytmusicapi ou le décodage des flux | E | E | tests de contrat quotidiens (`contract.yml`) ; source isolée derrière des interfaces de repository ; mise à jour du serveur sans republier l'app ; message clair à l'utilisateur, jamais de plantage |
| R2 | **Lecture sur le web** : le navigateur ne peut pas appeler directement les serveurs de YouTube (CORS), donc la résolution des flux sur l'appareil n'y fonctionne pas | E | E | en partie levé : le serveur relaie l'audio (ADR 0011) ; reste à authentifier l'élément audio du navigateur, qui ne peut pas envoyer l'en-tête `Authorization` (voir Q1) |
| R3 | Publication sur les stores refusée (application tierce reposant sur une API non officielle, lecture en arrière-plan normalement réservée à YouTube Premium) | E | M | cadre pédagogique : distribution par builds signés (GitHub Releases) ; pas de publication sur les stores prévue |
| R4 | Google restreint ou révoque le client OAuth du projet (quota, validation de l'application) | M | E | client ID propre au projet, périmètres minimaux ; parcours de reconnexion testé ; procédure documentée de remplacement du client ID |
| R5 | Les écoutes faites dans l'app n'apparaissent ni dans l'historique ni dans le Recap officiel de YouTube (US-STATS-01, exclue) | E | F | la rétrospective de l'app ne dépend que des données locales ; le Recap YouTube n'est jamais promis |
| R6 | Perte de la clé du coffre de statistiques | M | M | clé de récupération proposée à l'activation ; conséquence expliquée ; les statistiques locales restent intactes |
| R7 | Performances de la base chiffrée et du calcul des statistiques sur des appareils modestes | M | M | index et requêtes agrégées testées contre le calcul de référence ; calcul hors du fil d'interface ; mesure dans la recette |
| R8 | Portée du projet trop large pour l'équipe | E | M | MVP limité aux stories **M** ; stories **C** sacrifiables ; versions courtes et livrables |
| R9 | Écarts entre plateformes (audio en arrière-plan, téléchargements, stockage sécurisé sur le web) | M | M | builds des 6 plateformes en CI ; recette multi-plateformes avant chaque version ; limites du web affichées |
| R10 | Widget et vérification en arrière-plan sur iOS non testables sans Mac ni compte développeur Apple | E | M | Android d'abord ; construction iOS en CI ; limite indiquée dans les notes de version |

### 7.2 Questions ouvertes

| ID | Question | Options | À décider avant |
|---|---|---|---|
| Q1 | Comment lire l'audio sur le web (R2) ? | **a.** le serveur résout les flux et relaie l'audio pour le web uniquement (coût de bande passante, exposition aux CGU, l'IP du serveur porte toutes les lectures) ; **b.** web limité à la bibliothèque, aux statistiques et au pilotage d'un autre appareil (US-SYNC-02) ; **c.** retirer le web des plateformes de lecture | ADR 0011 : relais par le serveur pour toutes les plateformes ; pour le web, reste un jeton de flux à usage unique à définir |
| Q2 | Hébergement du serveur dans l'UE : quel fournisseur, quel budget ? | conteneur chez un hébergeur européen ; offre gratuite ou étudiante | version 0.2 |
| Q3 | Nom et identité visuelle de l'application | à proposer, sans reprise des marques YouTube et Spotify | version 1.0 |
| Q4 | Les cibles de performance BNF-02 à BNF-04 et les versions minimales de BNF-01 sont des propositions : sont-elles validées ? | valider ou ajuster après les premières mesures | version 0.3 |
| Q5 | Transmettre le titre écouté à Discord (US-PLAYER-13) est-il compatible avec la règle de vie privée ? | **a.** oui, désactivé par défaut et sur accord explicite ; **b.** non, story exclue | version 1.2 |
