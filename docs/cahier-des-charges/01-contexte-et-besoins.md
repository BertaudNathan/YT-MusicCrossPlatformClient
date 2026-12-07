# 1. Contexte et besoins

## 1.1 Contexte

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
audio sont résolus sur l'appareil ([sources-donnees.md](../conventions/sources-donnees.md)).

## 1.2 Objectifs

| # | Objectif | Indicateur de réussite |
|---|---|---|
| O1 | Écouter son compte YouTube Music sur tous ses appareils avec une seule application | les 6 plateformes construites par la CI ; parcours connexion → lecture validé sur chacune |
| O2 | Offrir une expérience de lecture comparable à Spotify | file d'attente complète, lecture en arrière-plan et contrôles système sur mobile et desktop |
| O3 | Rester utilisable sans réseau | tous les scénarios `REC-OFFLINE-*` passent en mode avion |
| O4 | Garder l'activité cohérente avec le compte YouTube | écoutes, likes et playlists visibles sur music.youtube.com (`REC-STATS-001`) |
| O5 | Donner à l'utilisateur ses propres statistiques et une rétrospective annuelle | tops et minutes conformes à un jeu d'écoutes connu (`REC-STATS-004`) |
| O6 | Protéger la vie privée : personne d'autre que l'utilisateur ne peut relier ses écoutes à lui | aucune donnée d'écoute identifiable hors de l'appareil ; revue RGPD sans réserve |
| O7 | Être accessible | RGAA 4.1 / WCAG 2.2 niveau AA sur les parcours principaux, vérifié par tests et audit manuel |

## 1.3 Personas

| Persona | Profil | Attentes principales |
|---|---|---|
| **Léa**, 22 ans, étudiante | Android, trajets en métro sans réseau, forfait limité | téléchargements, Wi-Fi uniquement, lecture fiable hors-ligne |
| **Karim**, 34 ans, développeur | Windows au travail, iPhone le reste du temps, utilise surtout le clavier | client desktop, raccourcis clavier, reprendre l'écoute d'un appareil à l'autre |
| **Sophie**, 45 ans, malvoyante | iPhone avec VoiceOver, texte agrandi à 200 % | tout utilisable au lecteur d'écran, annonces claires, aucune information portée par la couleur seule |
| **Tom**, 28 ans, passionné de statistiques | plusieurs appareils, écoute beaucoup | tops précis, minutes écoutées, rétrospective de fin d'année, sans être pisté |

## 1.4 Périmètre

**Inclus**

- Connexion obligatoire à un compte YouTube Music (comptes de marque compris).
- Lecture audio, file d'attente, recherche, bibliothèque, likes, playlists, recommandations.
- Mode hors-ligne : consultation, écritures différées, téléchargements chiffrés.
- Paroles synchronisées, clips vidéo.
- Historique d'écoute local, statistiques annuelles, rétrospective « Mon année en musique ».
- Synchronisation entre appareils (lecture en cours, statistiques chiffrées de bout en bout).
- Français et anglais, thèmes clair et sombre, contraste élevé.

**Exclus** (voir aussi les stories **W**)

- Mode invité, création de compte YouTube, abonnement ou paiement.
- Export de fichiers audio hors de l'application.
- Podcasts, mise en ligne de sa propre musique, fonctions sociales (amis, commentaires).
- Android Auto, CarPlay, montres connectées, Chromecast et AirPlay (versions ultérieures).
- Publication sur les stores (voir [07-risques.md](07-risques.md), R3).

## 1.5 Besoins fonctionnels

| ID | Besoin | Epic |
|---|---|---|
| BF-01 | Se connecter avec son compte YouTube Music ; aucun contenu sans session valide | AUTH |
| BF-02 | Rechercher titres, albums, artistes, playlists et clips | SEARCH |
| BF-03 | Écouter un titre, un album, une playlist ou une radio, en arrière-plan, avec les contrôles du système | PLAYER |
| BF-04 | Gérer la file d'attente : ajouter, lire ensuite, réordonner, retirer, aléatoire, répétition | QUEUE |
| BF-05 | Consulter et modifier sa bibliothèque et ses titres aimés, synchronisés avec le compte | LIBRARY |
| BF-06 | Créer, modifier, réordonner et supprimer ses playlists | PLAYLIST |
| BF-07 | Découvrir de la musique : accueil personnalisé, radios, titres similaires | HOME |
| BF-08 | Afficher les paroles, synchronisées quand elles existent | LYRICS |
| BF-09 | Regarder le clip d'un titre et basculer entre audio et vidéo | VIDEO |
| BF-10 | Utiliser l'application sans réseau et télécharger des titres | OFFLINE |
| BF-11 | Faire compter ses écoutes dans l'historique YouTube | STATS |
| BF-12 | Consulter ses statistiques annuelles et sa rétrospective | STATS |
| BF-13 | Retrouver sa lecture et ses statistiques sur ses autres appareils | SYNC |
| BF-14 | Maîtriser ses données : réglages, export, suppression, conservation | PRIVACY |
| BF-15 | Choisir langue, thème, qualité audio, stockage | SETTINGS |

## 1.6 Besoins non fonctionnels

| ID | Besoin | Cible | Détail |
|---|---|---|---|
| BNF-01 | Plateformes | web, Windows 10+, macOS 12+, Linux (Ubuntu 22.04+), Android 8+, iOS 15+ | navigateurs : deux dernières versions de Chrome, Edge, Firefox, Safari |
| BNF-02 | Démarrage à froid | < 2 s sur un Android milieu de gamme | session restaurée sans réseau |
| BNF-03 | Début de lecture | < 1,5 s en streaming (4G), < 300 ms pour un titre téléchargé | |
| BNF-04 | Fluidité | 60 images/s en défilement de listes de 1 000 titres | listes virtualisées |
| BNF-05 | Hors-ligne | aucune fonctionnalité ne plante ni ne bloque sans réseau | [06](06-contraintes.md), [offline.md](../conventions/offline.md) |
| BNF-06 | Accessibilité | RGAA 4.1 / WCAG 2.2 AA | [06](06-contraintes.md) |
| BNF-07 | Sécurité | OWASP Top 10, MASVS L1, OWASP API Top 10 | [06](06-contraintes.md) |
| BNF-08 | Vie privée | RGPD, protection dès la conception, aucun traceur | [06](06-contraintes.md) |
| BNF-09 | Langues | anglais et français, ajout d'une langue sans toucher au code | [i18n.md](../conventions/i18n.md) |
| BNF-10 | Qualité | couverture ≥ 90 %, 0 avertissement d'analyse, fonctions ≤ 30 lignes | [tests.md](../conventions/tests.md) |
| BNF-11 | Maintenabilité | DDD, source de données remplaçable sans toucher au domaine | [ADR 0001](../adr/0001-monorepo-flutter-et-serveur-python.md) |
| BNF-12 | Résilience aux changements YouTube | panne de décodage détectée en moins de 24 h | tests de contrat quotidiens |
