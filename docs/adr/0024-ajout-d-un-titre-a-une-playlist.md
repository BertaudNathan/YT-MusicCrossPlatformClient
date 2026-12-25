# ADR 0024 — Ajout d'un titre à une playlist

- Statut : accepté
- Date : 2026-12-25

## Contexte

US-PLAYLIST-02 : ajouter un titre à une playlist du compte depuis n'importe où, même sans
réseau. `playlistItems.insert` de l'API YouTube Data ajoute le titre à **chaque** appel : une
requête rejouée par la file d'envoi (réponse perdue) créerait un doublon.

## Décision

- **Contrat** ([openapi.json](../api/openapi.json)) :
  `PUT /v1/playlists/{playlistId}/tracks/{videoId}` veut dire « ce titre est dans cette
  playlist ». Le serveur cherche le titre dans la playlist (`playlistItems.list`, 1 unité de
  quota), puis ne l'insère à la fin que s'il n'y est pas (`playlistItems.insert`, 50 unités).
  La route est donc idempotente sans clé, et le serveur ne garde rien. Playlist pleine ou non
  modifiable : `409 playlist_refused`. Titre ou playlist disparus : `404 not_found`.
- **File d'envoi** (ADR 0019) : `playlist.add`, avec la playlist et le titre pour cible, pour
  que deux ajouts à la même playlist ne se remplacent pas. Le détail garde le titre et le nom
  de la playlist, pour les montrer dans « Modifications à synchroniser ».
- **Sur l'appareil** : le titre est mis tout de suite à la fin de la playlist, si elle a déjà
  été ouverte, et compté dans la bibliothèque. Une synchronisation réapplique les ajouts en
  attente. Supprimer la playlist les retire de la file (ADR 0023).
- **Doublons** : un titre déjà dans la playlist n'est pas ajouté. L'app le dit quand elle le
  sait (playlist déjà ouverte ici, ou ajout en attente).
- **Interface** : « Ajouter à une playlist » dans le menu de chaque titre (recherche, album,
  artiste, titres aimés, playlist, file d'attente), et un bouton dans le lecteur plein écran.
  Une boîte de dialogue liste les playlists du compte ; en toucher une ajoute le titre.

## Conséquences

- On ne peut pas mettre deux fois le même titre dans une playlist depuis l'app. Les doublons
  créés ailleurs restent.
- Deux ajouts simultanés du même titre, depuis deux appareils, peuvent encore faire un doublon.
- Une playlist créée et pas encore envoyée n'est pas proposée : elle n'a pas d'identifiant.
- Un titre déjà dans une playlist jamais ouverte sur l'appareil est annoncé « ajouté », et le
  nombre de titres affiché est trop grand d'une unité jusqu'à la synchronisation suivante.
- Un ajout refusé reste visible sur l'appareil jusqu'à la synchronisation suivante, et est
  montré en échec. L'ajouter encore remplace l'ajout refusé et le renvoie.
