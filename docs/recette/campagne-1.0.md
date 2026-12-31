# Campagne de recette de la 1.0

Critère de sortie de la 1.0 : chaque scénario exécuté sur chacune de ses plateformes, sans anomalie
bloquante ni majeure ([cahier des charges, §4.6](../cahier-des-charges.md#46-critères-de-sortie-dune-version)).

Une case par plateforme : `☐` à faire, `✔` réussi, `✘` échoué, `—` sans objet. Une case ne passe à
`✔` qu'après un essai par une personne sur l'app installée ; un test automatique ne suffit pas.
Les limites d'une plateforme (lecture sur le web, par exemple) sont écrites dans le scénario.

| | Android | iOS | Windows | macOS | Linux | Web |
|---|---|---|---|---|---|---|
| Version et date | | | | | | |
| Appareil et testeur | | | | | | |

## Priorité critique

| Scénario | Android | iOS | Windows | macOS | Linux | Web |
|---|---|---|---|---|---|---|
| [REC-AUTH-001](auth.md) — Aucun contenu accessible sans compte, y compris par lien profond | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-AUTH-002](auth.md) — Connexion par code avec un compte Google | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-AUTH-004](auth.md) — Relance hors-ligne avec une session existante | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-AUTH-005](auth.md) — Jeton révoqué : reconnexion au même compte sans perte | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-AUTH-009](auth.md) — Déconnexion : jetons effacés et accès révoqué | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-AUTH-008](auth.md) — Déconnexion en supprimant les données de l'appareil | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-AUTH-006](auth.md) — Changement de compte : les données d'un compte invisibles depuis l'autre | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-LIBRARY-005](library.md) — Retrouver sa bibliothèque | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-006](library.md) — Bibliothèque sans réseau | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-007](library.md) — Ouvrir et écouter une playlist | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-009](library.md) — Aimer un titre, puis ne plus l'aimer | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-OFFLINE-001](offline.md) — Écouter une playlist téléchargée en mode avion | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-OFFLINE-003](offline.md) — Perdre le réseau pendant la lecture | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-OFFLINE-004](offline.md) — Bandeau hors connexion annoncé au lecteur d'écran | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-OFFLINE-005](offline.md) — Retrouver ses téléchargements après une déconnexion | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-PLAYER-001](player.md) — Lancer la lecture d'un titre depuis la recherche | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-PLAYER-002](player.md) — Contrôler la lecture | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-RGPD-001](rgpd.md) — Export de l'historique et des statistiques | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-RGPD-002](rgpd.md) — Suppression d'une écoute, d'une année ou de tout | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-RGPD-003](rgpd.md) — Durée de conservation et purge automatique | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-RGPD-005](rgpd.md) — Pages légales accessibles sans connexion | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-RGPD-006](rgpd.md) — Information et choix pour l'historique d'écoute | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-SEARCH-001](search.md) — Rechercher et entendre le nombre de résultats | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-STATS-004](stats.md) — Minutes, top artistes et top titres de l'année | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-STATS-006](stats.md) — Rétrospective « Mon année en musique » | ☐ | ☐ | ☐ | ☐ | ☐ | — |

## Priorité haute

| Scénario | Android | iOS | Windows | macOS | Linux | Web |
|---|---|---|---|---|---|---|
| [REC-A11Y-001](accessibilite.md) — Tout faire au clavier, avec un focus visible | — | — | ☐ | ☐ | ☐ | ☐ |
| [REC-A11Y-002](accessibilite.md) — Lire une confirmation en texte agrandi | ☐ | ☐ | — | — | — | — |
| [REC-A11Y-003](accessibilite.md) — Utiliser l'app web avec un lecteur d'écran | — | — | — | — | — | ☐ |
| [REC-AUTH-003](auth.md) — Échecs de la connexion par code | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-AUTH-010](auth.md) — Changer de compte ou de chaîne (compte de marque) | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-001](library.md) — Explorer un album puis son artiste | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-003](library.md) — Ouvrir l'album et l'artiste d'un titre | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-008](library.md) — Playlist sans réseau, puis supprimée | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-010](library.md) — Aimer un titre sans réseau | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-011](library.md) — Créer une playlist depuis la bibliothèque | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-012](library.md) — Créer une playlist sans réseau | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-013](library.md) — Modifier une playlist | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-014](library.md) — Supprimer une playlist | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-015](library.md) — Ajouter un titre à une playlist | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-016](library.md) — Retirer et réordonner les titres d'une playlist | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-018](library.md) — Modifier plusieurs titres d'une playlist à la fois | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-019](library.md) — Enregistrer un album et un artiste | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-024](library.md) — La playlist automatique des titres aimés | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-OFFLINE-002](offline.md) — Modifier une playlist hors-ligne, puis synchroniser | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-OFFLINE-006](offline.md) — Voir, réessayer et oublier les modifications pas encore synchronisées | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-OFFLINE-007](offline.md) — Pochettes visibles sans réseau, oubliées à la déconnexion | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-OFFLINE-008](offline.md) — Télécharger en Wi-Fi uniquement, dans la qualité choisie | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-OFFLINE-009](offline.md) — Notification d'avancement et page des téléchargements | ☐ | ☐ | ☐ | — | — | — |
| [REC-PLAYER-003](player.md) — Titre illisible, réseau perdu, web | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-PLAYER-004](player.md) — Lecture en arrière-plan et contrôles du système | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-PLAYER-005](player.md) — Lecteur plein écran | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-PLAYER-006](player.md) — Piloter la lecture au clavier | — | — | ☐ | ☐ | ☐ | ☐ |
| [REC-QUEUE-001](queue.md) — Voir la file d'attente | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-QUEUE-002](queue.md) — Lire ensuite, ajouter à la file | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-QUEUE-003](queue.md) — Réordonner et retirer, au doigt, au clavier, au lecteur d'écran | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-QUEUE-004](queue.md) — Aléatoire et répétition | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-RGPD-007](rgpd.md) — Données des autres sessions | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-SEARCH-002](search.md) — Filtrer les résultats | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-SEARCH-003](search.md) — Recherches récentes gardées sur l'appareil et effaçables | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-SEARCH-004](search.md) — Recherche sans réseau, dans le contenu de l'appareil | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-I18N-002](settings.md) — Choisir la langue de l'app (persistante après redémarrage) | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-SETTINGS-001](settings.md) — Choisir le thème | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |

## Priorité moyenne

| Scénario | Android | iOS | Windows | macOS | Linux | Web |
|---|---|---|---|---|---|---|
| [REC-LIBRARY-002](library.md) — Page d'album sans réseau ou introuvable | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-004](library.md) — Pages déjà vues : instantanées, même sans réseau | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-017](library.md) — Rouvrir une playlist dans la journée | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-020](library.md) — Albums et artistes enregistrés sans réseau, propres au compte | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-LIBRARY-021](library.md) — Filtrer la bibliothèque | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-022](library.md) — Trier chaque onglet de la bibliothèque | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-LIBRARY-023](library.md) — Ouvrir l'album et l'artiste d'un titre aimé ou d'une playlist | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-OFFLINE-010](offline.md) — Espace occupé, limite de stockage et suppression | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-PLAYER-007](player.md) — Reprendre la lecture au relancement | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-PLAYER-008](player.md) — Qualité audio en Wi-Fi et en données mobiles | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-PLAYER-009](player.md) — Gestes du lecteur plein écran | ☐ | ☐ | ☐ | ☐ | ☐ | — |
| [REC-PLAYER-010](player.md) — Gestes du mini-lecteur | ☐ | ☐ | — | — | — | — |
| [REC-SEARCH-005](search.md) — Suggestions pendant la saisie | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-SETTINGS-002](settings.md) — Réduire les animations | ☐ | ☐ | ☐ | ☐ | ☐ | ☐ |
| [REC-STATS-007](stats.md) — Statistiques d'une année précédente | ☐ | ☐ | ☐ | ☐ | ☐ | — |

## Serveur

| Scénario | Résultat |
|---|---|
| [REC-PLAYER-011](player.md) — Cache audio d'un serveur privé | ☐ |

## Anomalies

| N° | Scénario | Plateforme | Constat | Gravité | Issue |
|---|---|---|---|---|---|
