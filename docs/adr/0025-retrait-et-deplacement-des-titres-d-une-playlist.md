# ADR 0025 — Retrait et déplacement des titres d'une playlist

- Statut : accepté
- Date : 2026-12-25

## Contexte

US-PLAYLIST-03 : retirer et réordonner les titres d'une playlist du compte, même sans réseau.
Un même titre peut être plusieurs fois dans une playlist : son `videoId` ne dit pas de quelle
copie il s'agit. YouTube désigne une place par un numéro ; or une modification attend parfois
longtemps dans la file d'envoi : la playlist a pu changer ailleurs, et un numéro ne désignerait
plus la même place.

Ouvrir une playlist la relisait à chaque fois : 1 + 2 unités de quota par page de 50 titres.

## Décision

- **Ligne** : `GET /v1/playlists/{playlistId}` donne l'`itemId` de chaque titre, l'identifiant
  de sa ligne chez YouTube. L'app le garde (schéma 10, `playlist_tracks.item_id`) et désigne
  une ligne par le titre et cet identifiant. Un titre ajouté sur l'appareil n'en a pas avant la
  synchronisation suivante : sans lui, c'est la première copie du titre. Une playlist n'a alors
  pas d'autre copie de ce titre, puisque l'ajout l'aurait refusé (ADR 0024).
- **Retirer** ([openapi.json](../api/openapi.json)) :
  `DELETE /v1/playlists/{playlistId}/tracks/{videoId}?itemId=…` retire cette ligne, et elle
  seule. Sans `itemId`, `keep` premières copies restent. Le serveur lit d'abord les copies du
  titre (`playlistItems.list` avec `videoId`, 1 unité), puis supprime (`playlistItems.delete`,
  50 unités).
- **Déplacer** : `PUT /v1/playlists/{playlistId}/tracks/{videoId}/position` avec
  `{"itemId": …, "after": {"videoId": …, "itemId": …} | null}` place la ligne juste après une
  autre, ou au début. Le serveur demande la place des deux lignes seulement (1 unité chacune),
  sans lire le reste de la playlist : sa taille ne compte pas. Il n'écrit
  (`playlistItems.update`, 50 unités) que si la ligne n'est pas déjà à sa place. Si l'une des
  deux n'y est plus : `404 not_found`. Playlist triée automatiquement : `409 playlist_refused`.
- **File d'envoi** (ADR 0019) : `playlist.remove` et `playlist.move`. Les modifications des
  titres s'appuient les unes sur les autres : elles sont toutes envoyées, dans l'ordre, chacune
  avec sa propre cible. Seule exception : deux déplacements de la même ligne qui se suivent,
  dont seul le dernier compte. Modifier une ligne oublie ses modifications refusées, qui
  l'annuleraient une fois réessayées.
- **Issue** : un retrait qui répond 404 est réussi, il n'y a plus rien à retirer. Un déplacement
  qui répond 404 est montré en échec, pour prévenir l'utilisateur (offline.md).
- **Sur l'appareil** : les modifications en attente sont appliquées dans l'ordre à la playlist
  gardée, tout de suite puis après chaque synchronisation.
- **Cache de 24 heures** : ouvrir une playlist synchronisée depuis moins de 24 heures ne demande
  rien au serveur. Elle est rafraîchie par son bouton de synchronisation, en la tirant vers le
  bas, et juste avant l'envoi d'une modification (nom, titres…). Ce rafraîchissement a lieu dans
  la file d'envoi, pas pendant le geste : l'écran répond tout de suite, même hors-ligne. Il est
  sauté si la playlist a été synchronisée depuis moins d'une minute, pour que des modifications
  à la suite ne la relisent qu'une fois, et un échec ne retient pas l'envoi. Une playlist gardée
  par une version précédente, dont les copies ne se distinguent pas, est relue à l'ouverture.
- **Taille** : 5 000 titres au plus au lieu de 1 000. Le serveur lit les durées en parallèle des
  pages (4 à la fois), et l'app attend la réponse 2 minutes.
- **Interface** : le menu de chaque titre propose « Monter », « Descendre » et « Retirer de la
  playlist ». Pour plusieurs titres, un mode édition travaille sur un brouillon
  (`PlaylistRearrangement`), rejoué sur la playlist si elle est synchronisée entre-temps.
  « Valider » le compare à la playlist de départ et n'envoie que le nécessaire : un retrait par
  ligne retirée, puis un déplacement par ligne hors de la plus longue suite restée dans l'ordre.
  Tout est appliqué sur l'appareil en une écriture. Les menus et les raccourcis suffisent au
  clavier et au lecteur d'écran, à qui la nouvelle place est annoncée.

## Conséquences

- Un changement fait ailleurs (music.youtube.com) peut n'apparaître qu'après 24 heures, ou à la
  synchronisation demandée. La page dit la date de la dernière.
- Relire une playlist de 5 000 titres coûte environ 200 unités de quota et autant de requêtes :
  la première ouverture est longue.
- L'API YouTube Data n'a pas d'écriture groupée : chaque titre retiré, déplacé, aimé ou ajouté
  coûte 50 unités. Avec le quota par défaut de 10 000 unités par jour, environ 200 titres par
  jour pour tous les utilisateurs ; le reste attend dans la file d'envoi.
- Les vidéos supprimées ou privées, que l'app ne montre pas, restent où elles sont : elles
  peuvent se trouver entre deux titres voisins à l'écran.
- Au-delà de 5 000 titres, les suivants ne sont pas montrés.
- Une modification refusée reste visible sur l'appareil jusqu'à la synchronisation suivante, et
  est montrée en échec.
