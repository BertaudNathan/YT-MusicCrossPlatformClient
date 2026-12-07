# 3. User stories — données, vie privée et réglages

Même format que [02-user-stories-ecoute.md](02-user-stories-ecoute.md).

## OFFLINE — Hors-ligne et téléchargements

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-OFFLINE-01 | En tant qu'utilisateur sans réseau, je veux consulter ma bibliothèque et mes playlists telles qu'à la dernière synchronisation, afin de rester autonome | M | M | 0.4 |
| US-OFFLINE-02 | En tant qu'utilisateur, je veux télécharger un titre, un album ou une playlist, afin de l'écouter sans réseau | M | L | 0.5 |
| US-OFFLINE-03 | En tant qu'utilisateur au forfait limité, je veux télécharger en Wi-Fi uniquement et choisir la qualité, afin de maîtriser mes données | M | S | 0.5 |
| US-OFFLINE-04 | En tant qu'utilisateur, je veux voir l'espace occupé, fixer un quota et supprimer des téléchargements, afin de gérer mon stockage | S | M | 0.5 |
| US-OFFLINE-05 | En tant qu'utilisateur, je veux savoir clairement que je suis hors connexion et ce qui est indisponible, afin de ne pas être surpris | M | S | 0.4 |
| US-OFFLINE-06 | En tant qu'utilisateur, je veux voir les modifications en attente d'envoi et celles en échec, afin de savoir ce qui est synchronisé | S | S | 0.4 |

Critères d'acceptation :

- **US-OFFLINE-02** : téléchargement uniquement en ligne, avec reprise après coupure ; fichiers
  chiffrés, lisibles uniquement par l'app, exclus des sauvegardes cloud ; aucune URL de flux
  conservée ; non disponible sur le web, ce que l'interface explique (`REC-OFFLINE-001`).
- **US-OFFLINE-05** : bandeau persistant icône + texte, annoncé au lecteur d'écran à chaque
  changement ; contenu indisponible désactivé **et** expliqué (`REC-OFFLINE-004`).

## STATS — Historique, statistiques et rétrospective

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-STATS-01 | En tant qu'utilisateur, je veux que mes écoutes faites dans l'app comptent dans mon historique YouTube, afin que mes recommandations et mon Recap restent justes | M | M | 0.6 |
| US-STATS-02 | En tant qu'utilisateur, je veux que mon historique d'écoute soit enregistré sur mon appareil, afin de calculer mes statistiques | M | M | 0.6 |
| US-STATS-03 | En tant qu'utilisateur, je veux voir mes minutes écoutées, mon top 5 artistes et mon top 5 titres de l'année, afin de connaître mes habitudes | M | M | 0.6 |
| US-STATS-04 | En tant qu'utilisateur, je veux une rétrospective « Mon année en musique » en cartes successives, afin de revivre mon année | M | L | 0.6 |
| US-STATS-05 | En tant qu'utilisateur, je veux partager une image de ma rétrospective sans mon nom ni ma photo, afin de la montrer sans m'exposer | S | S | 1.1 |
| US-STATS-06 | En tant qu'utilisateur, je veux consulter les statistiques des années précédentes conservées, afin de comparer | S | S | 0.6 |

Critères d'acceptation :

- **US-STATS-01** : seules les écoutes qualifiées (≥ 30 s ou titre entier) sont envoyées,
  via l'outbox (hors-ligne → au retour du réseau) ; désactivable (`REC-STATS-001`,
  `REC-STATS-002`, `REC-STATS-003`, `REC-STATS-005`).
- **US-STATS-03** : règles de calcul de [stats.md](../conventions/stats.md) ; calcul sur
  l'appareil, hors-ligne ; chaque graphique a une alternative textuelle (`REC-STATS-004`).
- **US-STATS-04** : disponible dès le 1er décembre pour l'année en cours ; générée depuis les
  seules données locales, hors-ligne compris ; réservée au compte concerné connecté ;
  défilement manuel, animations désactivables ; données incomplètes signalées
  (`REC-STATS-006`).

## SYNC — Synchronisation entre appareils

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-SYNC-01 | En tant qu'utilisateur multi-appareils, je veux reprendre sur un appareil la lecture commencée sur un autre (titre, position, file), afin de continuer sans chercher | C | L | 1.2 |
| US-SYNC-02 | En tant qu'utilisateur multi-appareils, je veux piloter la lecture d'un appareil depuis un autre, afin de m'en servir comme télécommande | C | L | 1.2 |
| US-SYNC-03 | En tant qu'utilisateur multi-appareils, je veux retrouver mes statistiques sur tous mes appareils sans que le serveur sache qu'elles sont à moi, afin d'avoir des tops complets sans être pisté | C | L | 1.2 |

Critères d'acceptation :

- **US-SYNC-03** : opt-in, chiffrement de bout en bout, clé transférée par QR code ou clé de
  récupération, jamais par le serveur ; aucune requête du coffre ne porte le jeton Google
  (`REC-RGPD-004`).

## PRIVACY — Vie privée et droits RGPD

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

- **US-PRIVACY-03 à 05** : `REC-RGPD-001`, `REC-RGPD-002`, `REC-RGPD-003` ; la purge
  automatique est testée.
- **US-PRIVACY-06** : `REC-RGPD-005` ; textes en langage clair, en français et en anglais.

## SETTINGS — Réglages et personnalisation

| ID | Story | Prio | Taille | Version |
|---|---|---|---|---|
| US-SETTINGS-01 | En tant qu'utilisateur, je veux que l'app soit dans la langue de mon système, ou en choisir une, afin de la comprendre | M | S | 0.1 / 0.3 |
| US-SETTINGS-02 | En tant qu'utilisateur, je veux choisir le thème clair, sombre, système ou contraste élevé, afin d'être à l'aise visuellement | M | S | 0.3 |
| US-SETTINGS-03 | En tant qu'utilisateur, je veux réduire les animations indépendamment du système, afin d'éviter l'inconfort | S | S | 0.3 |

Critères d'acceptation :

- **US-SETTINGS-01** : la détection de la langue système est livrée (0.1) ; le choix manuel
  persistant arrive en 0.3 (`REC-I18N-001`, `REC-I18N-002`).

## A11Y — Accessibilité (stories transverses)

Ces stories s'appliquent à **chaque** epic ; elles sont vérifiées par les tests d'accessibilité
de chaque page et par un audit manuel avant 1.0 ([06-contraintes.md](06-contraintes.md)).

| ID | Story | Prio |
|---|---|---|
| US-A11Y-01 | En tant qu'utilisatrice de lecteur d'écran, je veux que chaque élément ait un nom clair et que les changements d'état soient annoncés, afin d'utiliser l'app sans voir l'écran | M |
| US-A11Y-02 | En tant qu'utilisateur de clavier, je veux atteindre et activer chaque fonction au clavier, avec un focus visible, afin de ne pas dépendre de la souris | M |
| US-A11Y-03 | En tant qu'utilisatrice malvoyante, je veux agrandir le texte à 200 % sans perte d'information, afin de lire confortablement | M |
| US-A11Y-04 | En tant qu'utilisateur ayant des difficultés motrices, je veux des cibles d'au moins 48 dp et des alternatives aux gestes complexes, afin de toucher sans erreur | M |
