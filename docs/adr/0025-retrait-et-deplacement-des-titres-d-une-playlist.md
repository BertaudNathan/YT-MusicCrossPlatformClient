# ADR 0025 — Retrait et déplacement des titres d'une playlist

- Statut : accepté
- Date : 2026-12-25

## Contexte

US-PLAYLIST-03 : retirer et réordonner les titres d'une playlist du compte, même sans réseau.
L'API YouTube Data désigne une ligne par un identifiant que l'app n'a pas, et une place par un
numéro. Une modification attend parfois longtemps dans la file d'envoi : la playlist a pu
changer ailleurs, et un numéro ne désignerait plus la même place.

## Décision

- **Retirer** ([openapi.json](../api/openapi.json)) :
  `DELETE /v1/playlists/{playlistId}/tracks/{videoId}?keep=N` veut dire « ce titre y est au plus
  N fois » (0 par défaut). Le serveur cherche ses copies (`playlistItems.list`, 1 unité de
  quota), garde les N premières et supprime les autres (`playlistItems.delete`, 50 unités
  chacune). Retirer un doublon envoie le nombre de copies à garder : rejouer ne retire rien de
  plus.
- **Déplacer** : `PUT /v1/playlists/{playlistId}/tracks/{videoId}/position` avec
  `{"after": videoId | null}` place le titre juste après un autre, ou au début. Le serveur lit la
  playlist (1 unité par page de 50 titres), calcule le numéro, et n'écrit
  (`playlistItems.update`, 50 unités) que si le titre n'est pas déjà à sa place. Si l'un des deux
  titres n'y est plus : `404 not_found`. Playlist triée automatiquement :
  `409 playlist_refused`.
- **File d'envoi** (ADR 0019) : `playlist.remove` et `playlist.move`. Les modifications des
  titres s'appuient les unes sur les autres : elles sont toutes envoyées, dans l'ordre, chacune
  avec sa propre cible. Seule exception : deux déplacements du même titre qui se suivent, dont
  seul le dernier compte. Modifier un titre oublie ses modifications refusées, qui
  l'annuleraient une fois réessayées.
- **Issue** : un retrait qui répond 404 est réussi, il n'y a plus rien à retirer. Un déplacement
  qui répond 404 est montré en échec, pour prévenir l'utilisateur (offline.md).
- **Sur l'appareil** : les modifications en attente sont appliquées dans l'ordre à la playlist
  gardée, tout de suite puis après chaque synchronisation.
- **Interface** : le menu de chaque titre propose « Monter », « Descendre » et « Retirer de la
  playlist ». Un titre se glisse aussi, par sa poignée à la souris, après un appui long au doigt.
  Le menu suffit au clavier et au lecteur d'écran, à qui la nouvelle place est annoncée.

## Conséquences

- Une playlist qui contient un doublon ne peut pas être réordonnée : « après ce titre » serait
  ambigu. La page le dit, et les doublons peuvent être retirés un par un.
- Monter un titre de plusieurs places par son menu demande un geste par place, mais un seul
  envoi.
- Les vidéos supprimées ou privées, que l'app ne montre pas, restent où elles sont : elles
  peuvent se trouver entre deux titres voisins à l'écran.
- Au-delà des 1 000 premiers titres, un titre n'est pas trouvé et ne peut pas être déplacé.
- Une modification refusée reste visible sur l'appareil jusqu'à la synchronisation suivante, et
  est montrée en échec.
