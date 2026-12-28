# ADR 0032 — Limite de stockage des téléchargements

- Statut : accepté
- Date : 2026-12-28

## Contexte

US-OFFLINE-04 demande de voir l'espace occupé par les téléchargements, de fixer un quota et
de supprimer. [offline.md](../conventions/offline.md) prévoit une éviction des titres les
moins récemment utilisés (LRU). Deux risques : effacer des titres sans que l'utilisateur
s'y attende, et une playlist plus grande que la limite qui s'effacerait elle-même en boucle.

## Décision

- **Espace occupé** : taille réelle des fichiers audio chiffrés du compte connecté, mesurée
  sur le disque à chaque changement (dans un isolat), jamais gardée en base. Affiché dans les
  réglages et en tête de la page des téléchargements. L'espace des autres comptes de
  l'appareil n'est pas montré.
- **Limite** : réglage de l'appareil (`DownloadQuota` : sans limite, 1, 2, 5, 10 ou 20 Go,
  unités décimales), « Sans limite » par défaut, appliqué aux téléchargements de chaque
  compte séparément.
- **Éviction** : un titre reçu qui dépasse la limite remplace les titres les moins récemment
  écoutés (à défaut d'écoute, l'heure de la demande), et seulement ceux **demandés avant
  lui**. S'il ne tient toujours pas, il est refusé (`noRoom`), avec les titres encore attendus
  du même lot ou d'avant : les recevoir gaspillerait le réseau. La page des téléchargements
  l'explique ; ils peuvent être redemandés.
- **Baisser la limite** sous l'espace occupé supprime les titres en trop **après
  confirmation**, qui en donne le nombre. Rien n'est supprimé au lancement ni au changement
  de compte.
- **Dernière lecture** : colonne `played_at` de la table `downloads` (version 14 de la base
  chiffrée de l'espace), une seule date par titre, écrasée à chaque lecture. Ce n'est pas
  l'historique d'écoute (US-STATS-02) : elle ne sert qu'à l'éviction et part avec le titre.
- « Supprimer tous les téléchargements », avec confirmation, sur la page des téléchargements.

## Conséquences

- La taille d'un titre n'est connue qu'une fois reçu : la limite peut être dépassée d'un
  titre le temps de décider, et un titre refusé a été transféré pour rien.
- Les images gardées avec les titres (base de l'espace) ne sont pas comptées : quelques
  dizaines de Ko par titre.
- Un titre redemandé après un refus compte comme une nouvelle demande : il peut alors
  remplacer des titres demandés avant.
