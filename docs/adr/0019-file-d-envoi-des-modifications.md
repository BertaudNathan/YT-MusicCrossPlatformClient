# ADR 0019 — File d'envoi des modifications (outbox)

- Statut : accepté
- Date : 2026-12-15

## Contexte

Les écritures du jalon 0.4 (aimer un titre, modifier les playlists) doivent être
appliquées tout de suite, même sans réseau, puis envoyées au compte
([offline.md](../conventions/offline.md)). Chaque écriture coûte 50 unités du quota de
l'API YouTube Data (ADR 0018) : un envoi répété sans fin, ou un titre aimé et retiré dix
fois hors-ligne envoyé dix fois, épuiserait le quota du projet.

## Décision

- Une file d'envoi commune, dans `core` : `PendingChange` (opération, cible, détail au
  format choisi par l'opération, heure, nombre d'essais, prochain essai, échec), gardée dans
  la base chiffrée de l'espace du compte (schéma 7 : table `pending_changes`) ; en mémoire
  le temps de la session sur le web.
- Une modification **remplace** celle de même opération et de même cible pas encore
  envoyée : seule la dernière compte (aimer puis retirer hors-ligne n'envoie qu'un
  retrait). Les opérations dont l'ordre compte (US-PLAYLIST-05) auront une cible qui les
  distingue.
- `ReplayOutbox` rejoue la file **dans l'ordre**. Envoyée : oubliée. Refusée pour de bon
  (404, 422, détail illisible, opération inconnue) : marquée en échec, gardée et montrée
  plus tard (US-OFFLINE-06), la suite continue. Échec temporaire (réseau, 5xx, 429,
  `quotaExceeded`) : la file s'arrête, pour garder l'ordre, et attend 30 s doublées à
  chaque essai, une heure au plus. Session refusée : arrêt sans compter d'essai, jusqu'à la
  reconnexion.
- Chaque opération a son `ChangeSender` dans sa feature ; l'envoi passe par les routes
  idempotentes du serveur (`PUT` et `DELETE /v1/library/liked-tracks/{videoId}` pour les
  titres aimés).
- Le rejeu est lancé après chaque modification, avant chaque synchronisation de la
  bibliothèque (le compte connaît alors les modifications), et au prochain essai prévu,
  jamais deux à la fois. Une synchronisation réapplique les modifications pas encore
  envoyées à ce que renvoie le compte.

## Conséquences

- Le retour du réseau n'est pas encore détecté : une modification faite hors-ligne part au
  prochain essai prévu (une heure au plus) ou à la prochaine ouverture de la bibliothèque.
  La sonde de connectivité (`ConnectivityStatus`, US-OFFLINE-05) déclenchera le rejeu.
- Une modification en échec reste dans l'espace du compte jusqu'à sa suppression ; l'écran
  des modifications en attente (US-OFFLINE-06) les montrera et permettra de les effacer.
- Le détail d'un titre aimé garde ce que la bibliothèque en affiche (titre, artistes,
  durée, pochette) pour le montrer avant l'envoi : donnée personnelle notée au registre
  RGPD (T8).
