# ADR 0023 — Modification et suppression d'une playlist

- Statut : accepté
- Date : 2026-12-25

## Contexte

US-PLAYLIST-04 : modifier (nom, description, visibilité, image) ou supprimer une playlist du
compte, même sans réseau. `playlists.update` de l'API YouTube Data remplace la ressource : un
champ absent est **effacé**. L'app ne connaissait pas la description des playlists. Une
synchronisation remplace ce que l'appareil garde : sans précaution, elle annulerait une
modification pas encore envoyée.

## Décision

- **Contrat** ([openapi.json](../api/openapi.json)) :
  - `PUT /v1/playlists/{playlistId}`, avec la playlist entière (`PlaylistDraft`, comme à la
    création), et `DELETE /v1/playlists/{playlistId}`. Ils renvoient `204`, ou
    `409 playlist_refused` si le compte ne peut pas écrire cette playlist. 50 unités de quota
    chacun.
  - `GET /v1/playlists/{playlistId}` donne aussi `description`.
  - Rejouer l'un ou l'autre ne change rien : pas de clé d'idempotence. Rien n'est gardé par le
    serveur.
- **Description gardée** avec chaque playlist ouverte (schéma 9, colonne `description`),
  `null` tant qu'elle n'est pas connue. « Modifier » est désactivé jusque-là ; la description
  arrive avec la synchronisation à l'ouverture de la page : sinon, elle serait effacée.
- **File d'envoi** (ADR 0019) : `playlist.update` et `playlist.delete`, avec la playlist pour
  cible. Mise en file, la modification est appliquée aussitôt à la bibliothèque, à la playlist
  ouverte et à l'image gardées.
  - Une modification remplace la précédente pas encore envoyée, et en reprend l'image si elle
    n'en a pas de nouvelle.
  - Supprimer retire de la file la modification de la même playlist, en attente ou refusée.
  - Une synchronisation réapplique les modifications en attente à ce qu'elle reçoit ; une
    playlist supprimée ne réapparaît pas avant l'envoi.
  - Une suppression à laquelle le compte répond « introuvable » est réussie. Une modification,
    elle, est marquée en échec : la playlist a été supprimée ailleurs.
- **Interface** : boutons « Modifier » et « Supprimer » à côté de « Lire » et « Aléatoire »
  (composants.md, « Boutons d'action »), montrés seulement si la playlist est dans la
  bibliothèque. « Modifier » ouvre le formulaire de la création, rempli, dans la même boîte de
  dialogue. « Supprimer » demande confirmation en nommant la playlist, puis revient à la
  bibliothèque. Un message dit que c'est fait.

## Conséquences

- La dernière modification gagne : une modification faite entre-temps ailleurs est remplacée.
- Une modification ou une suppression refusée reste appliquée sur l'appareil jusqu'à la
  synchronisation suivante, qui remet l'état du compte ; l'image gardée d'une playlist
  supprimée n'est pas retrouvée.
- Une playlist créée et pas encore envoyée ne peut être ni modifiée ni supprimée.
- L'image d'une playlist peut être remplacée, pas retirée.
- Un réglage que l'app ne connaît pas (langue par défaut, posée par un autre outil) est effacé
  par une modification.
- Une playlist gardée par une version précédente, ouverte sans réseau, ne peut être modifiée
  qu'après une synchronisation.
