# Cahier des charges — Client YouTube Music multiplateforme

- Version : 1.0 (brouillon soumis à validation)
- Date : 2026-12-07
- Statut : à valider

Ce cahier des charges décrit **quoi** construire et **pourquoi**. Le **comment** (règles de
code, de test, de sécurité) est détaillé dans [CLAUDE.md](../../CLAUDE.md) et
[docs/conventions/](../conventions/) ; les décisions structurantes dans [docs/adr/](../adr/).
En cas de contradiction, les conventions font foi et ce document est corrigé.

## Sommaire

| Fichier | Contenu |
|---|---|
| [01-contexte-et-besoins.md](01-contexte-et-besoins.md) | contexte, objectifs, personas, périmètre, besoins fonctionnels et non fonctionnels |
| [02-user-stories-ecoute.md](02-user-stories-ecoute.md) | user stories : connexion, lecture, file d'attente, recherche, bibliothèque, playlists, découverte, paroles, clips |
| [03-user-stories-donnees.md](03-user-stories-donnees.md) | user stories : hors-ligne, statistiques, rétrospective, synchronisation, vie privée, paramètres |
| [04-priorisation-et-jalons.md](04-priorisation-et-jalons.md) | méthode de priorisation, MVP, découpage en versions, critères de sortie |
| [05-choix-techniques.md](05-choix-techniques.md) | choix techniques et leurs justifications, alternatives écartées |
| [06-contraintes.md](06-contraintes.md) | RGPD, sécurité, accessibilité, internationalisation, hors-ligne, performance, qualité, juridique |
| [07-risques.md](07-risques.md) | risques, impacts, parades et questions ouvertes |

Vocabulaire métier : [glossaire](../glossaire.md).

## Conventions de lecture

- **Identifiants** : besoins `BF-xx` (fonctionnels) et `BNF-xx` (non fonctionnels) ; user
  stories `US-<EPIC>-nn` ; scénarios de recette `REC-<THEME>-nnn` (définis dans les fichiers
  de conventions, puis détaillés dans `docs/recette/`).
- **Priorité** (méthode MoSCoW, voir [04](04-priorisation-et-jalons.md)) : **M** = indispensable
  au MVP, **S** = important, **C** = souhaitable, **W** = exclu de cette version.
- **Taille** : estimation relative **S** (≤ 2 jours), **M** (≤ 1 semaine), **L** (> 1 semaine,
  à découper avant d'être développée).
