# 4. Priorisation et jalons

## 4.1 Méthode

**MoSCoW**, appliquée à chaque story selon trois questions, dans l'ordre :

1. **La story est-elle exigée par une règle non négociable** (connexion obligatoire,
   hors-ligne, vie privée, accessibilité) ? → **M**.
2. **Sans elle, le produit répond-il encore aux objectifs O1 à O7** ([01](01-contexte-et-besoins.md)) ?
   Non → **M** ; oui mais l'expérience « type Spotify » en souffre nettement → **S**.
3. **Valeur / coût** : forte valeur et taille S ou M → **S** ; valeur d'agrément ou taille L
   avec dépendance technique risquée → **C**. Hors périmètre ou contraire aux CGU → **W**.

Le **MVP (version 1.0)** contient toutes les stories **M**. Les stories **S** et **C** suivent
par ordre de valeur, sans jamais bloquer une version.

## 4.2 Dépendances qui imposent l'ordre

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
- La **base locale et l'outbox** précèdent les écritures (likes, playlists) et l'envoi des
  écoutes à YouTube, qui doivent marcher hors-ligne dès leur première version.
- L'**historique** dépend du lecteur, qui mesure le temps réellement écouté.

## 4.3 Versions

| Version | Thème | Contenu (stories **M** sauf mention) | Statut |
|---|---|---|---|
| 0.1 | Socle | projet Flutter et serveur, design system, détection de langue, CI, hooks | livrée |
| 0.2 | Connexion | US-AUTH-01 à 07, US-PRIVACY-06 | à faire |
| 0.3 | Écouter | US-PLAYER-01 à 06, US-QUEUE-01 à 04, US-SEARCH-01 et 02, US-SETTINGS-01 à 03 | à faire |
| 0.4 | Ma bibliothèque | US-LIBRARY-*, US-PLAYLIST-*, US-OFFLINE-01, 05, 06 | à faire |
| 0.5 | Hors-ligne complet | US-OFFLINE-02 à 04, US-SEARCH-03 | à faire |
| 0.6 | Mes statistiques | US-STATS-01 à 04 et 06, US-PRIVACY-01 et 02 | à faire |
| **1.0** | **MVP** | US-PRIVACY-03 à 05 et 07, audit accessibilité, recette complète sur les 6 plateformes | à faire |
| 1.1 | Découvrir | US-HOME-*, US-LYRICS-*, US-QUEUE-05, US-STATS-05, US-PLAYER-07 (**S/C**) | à faire |
| 1.2 | Multi-appareils | US-SYNC-*, US-VIDEO-*, US-PLAYER-08 (**C**) | à faire |

Chaque version suit le flux Gitflow `release/X.Y.Z` ([git.md](../conventions/git.md)).

## 4.4 Synthèse MoSCoW

| Priorité | Stories |
|---|---|
| **M** | AUTH 01-03, 05-07 · PLAYER 01-04 · QUEUE 01-04 · SEARCH 01, 03 · LIBRARY 01-03, 05 · PLAYLIST 01-05 · OFFLINE 01-03, 05 · STATS 01-04 · PRIVACY 01-06 · SETTINGS 01-02 · A11Y 01-04 |
| **S** | AUTH 04 · PLAYER 05-06 · QUEUE 05 · SEARCH 02 · LIBRARY 04 · HOME 01-02 · LYRICS 01-03 · OFFLINE 04, 06 · STATS 05-06 · PRIVACY 07 · SETTINGS 03 |
| **C** | PLAYER 07-08 · HOME 03 · VIDEO 01-02 · SYNC 01-03 |
| **W** | mode invité ; export de fichiers audio ; podcasts ; mise en ligne de musique ; fonctions sociales ; Android Auto, CarPlay, montres ; Chromecast, AirPlay ; égaliseur |

Les stories **S** placées avant 1.0 (AUTH-04, PLAYER-05 et 06, SEARCH-02, LIBRARY-04,
OFFLINE-04 et 06, STATS-06, PRIVACY-07, SETTINGS-03) le sont parce qu'elles sont de petite
taille et touchent un écran développé dans la même version ; elles peuvent glisser en 1.1
sans bloquer la sortie.

## 4.5 Définition de « terminé »

Une story est terminée quand :

- ses critères d'acceptation et ses scénarios de recette passent ;
- la checklist de [CLAUDE.md](../../CLAUDE.md) §7 est respectée (tests d'abord, métriques,
  accessibilité, i18n, hors-ligne, RGPD) ;
- la CI (`ci-ok`) est verte et la PR relue.

## 4.6 Critères de sortie d'une version

- Toutes les stories **M** de la version terminées ; scénarios de recette de la version
  exécutés sur au moins Android, iOS, Windows et le web (les six plateformes pour 1.0).
- Aucune anomalie bloquante ou majeure ouverte.
- `/security-review` passé sur les changements touchant auth, réseau ou stockage.
- Pour 1.0 : audit RGAA manuel des parcours principaux, registre RGPD à jour
  ([06-contraintes.md](06-contraintes.md)).
