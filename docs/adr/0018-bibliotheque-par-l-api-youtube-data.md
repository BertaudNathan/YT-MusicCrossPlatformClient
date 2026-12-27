# ADR 0018 — Bibliothèque du compte par l'API YouTube Data v3

- Statut : accepté
- Date : 2026-12-14

## Contexte

Le jalon 0.4 (bibliothèque, likes, playlists) a besoin des données du compte. L'API interne
de YouTube Music refuse les jetons OAuth depuis août 2025 ; l'ADR 0010 a laissé deux pistes
à trancher avant ce jalon :

| Voie | Pour | Contre |
|---|---|---|
| **A. API YouTube Data v3** avec le jeton de l'utilisateur | officielle, documentée, stable ; lecture **et** écriture des playlists et des likes ; déjà utilisée pour `GET /v1/me` | quota de 10 000 unités par jour pour le projet (1 par page lue, 50 par écriture) ; ignore les albums et artistes enregistrés dans YouTube Music ; ne distingue pas titre et clip ; ni album ni page d'artiste pour un titre |
| **B. Client TV (`TVHTML5`)** avec le jeton | plus proche de la bibliothèque YouTube Music | non officiel, format TV à décoder, version du client à suivre ; écritures non vérifiées ; risque de blocage |
| **C. Hybride A + B** | la plus complète | les inconvénients des deux, deux adaptateurs à maintenir |

## Décision

**Voie A**, retenue par l'auteur du projet le 14/12/2026.

- Le serveur lit la bibliothèque avec l'API YouTube Data v3 et le **jeton de l'utilisateur**,
  sans vérification `tokeninfo` préalable : la requête ne rend que les données du
  propriétaire du jeton, comme `GET /v1/me`. Rien n'est conservé ni journalisé côté serveur.
- `GET /v1/library` renvoie :
  - les **playlists** du compte (`playlists.list`, `mine=true`) : identifiant, titre, nombre
    de titres, visibilité, pochette ; 500 au plus (10 pages de 50) ;
  - les **titres aimés** (`videos.list`, `myRating=like`) de la catégorie Musique (`10`),
    du plus récent au plus ancien ; 5 000 au plus (100 pages de 50, titres hors musique
    compris). La limite était de 1 000 jusqu'au 27 décembre 2026 : l'API mêle les vidéos
    aimées sur YouTube et les titres aimés sur YouTube Music, si bien qu'un compte qui aime
    aussi des vidéos hors musique n'en voyait qu'une petite part (200 sur plus de 1 000).
    L'app attend la bibliothèque 2 minutes, comme une playlist (ADR 0025). L'artiste est le nom de la chaîne, sans le suffixe « - Topic » des chaînes
    générées par YouTube Music.
  - Un élément mal formé est écarté ; une pochette hors des domaines d'images de Google
    aussi. Coût : 2 à 110 unités de quota par synchronisation.
- Les **albums et artistes enregistrés** ne sont pas exposés par l'API : ils seront gardés
  dans l'espace local du compte quand l'utilisateur les ajoutera (US-LIBRARY-03), sans
  synchronisation avec YouTube Music.
- Côté app, la bibliothèque est gardée dans la base chiffrée de l'espace du compte
  (schéma 5 : tables `library_playlists` et `liked_tracks`, date de synchronisation dans
  `space_settings`). L'interface la lit toujours sur l'appareil (offline.md) ; ouvrir la page
  Bibliothèque la synchronise, et la synchronisation remplace tout en une transaction. En
  cas d'échec, la bibliothèque gardée reste affichée avec sa date. Tables plutôt que corps
  JSON : les likes et modifications hors-ligne (outbox, US-LIBRARY-02, US-PLAYLIST-05) les
  modifieront ligne par ligne.
- `GET /v1/playlists/{playlistId}` (US-PLAYLIST-06, ajouté le 15/12/2026) ouvre une
  playlist que le compte peut voir : `playlists.list` (`id`) pour sa description, puis par
  page de 50 `playlistItems.list` pour ses titres dans l'ordre et `videos.list` (`id`) pour
  leurs durées. Une vidéo supprimée ou privée, que `videos.list` ne rend pas, est omise ;
  5 000 titres au plus (1 000 avant l'ADR 0025). Coût : 1 + 2 unités par page de 50, soit 201
  au plus. Une playlist
  invisible du compte, ou inconnue, est introuvable (404 `not_found`). Côté app, chaque
  playlist ouverte est gardée dans l'espace du compte (schéma 6 : tables `kept_playlists`
  et `playlist_tracks`, un titre pouvant y figurer deux fois) ; une playlist introuvable,
  ou absente de la bibliothèque à sa synchronisation suivante, est oubliée.
- Les albums et artistes enregistrés (US-LIBRARY-03, ajouté le 18/12/2026) sont gardés dans
  l'espace du compte (schéma 11 : table `saved_items`), du dernier enregistré au premier,
  sans route serveur ni file d'envoi : rien n'est envoyé au compte. Ils ne suivent donc pas
  l'utilisateur sur un autre appareil ni sur music.youtube.com.
- `PUT` et `DELETE /v1/library/liked-tracks/{videoId}` (US-LIBRARY-02, ajoutés le
  15/12/2026) aiment un titre ou ne l'aiment plus avec `videos.rate` (`like` ou `none`),
  50 unités chacun. Idempotents : l'app les rejoue depuis sa file d'envoi (ADR 0019). Une
  vidéo inconnue de YouTube est introuvable (404 `not_found`).

## Conséquences

- Les écritures à venir (aimer un titre : `videos.rate` ; playlists : `playlists.insert`,
  `playlistItems.insert` / `delete` / `update`) passeront par la même API, 50 unités chacune.
  L'outbox devra regrouper et espacer les envois pour rester dans le quota, et traiter
  `quotaExceeded` (502 `oauth_unavailable`) comme une erreur temporaire.
- Un titre aimé est présenté comme un titre, même si c'est un clip ; son album et ses
  artistes, que l'API ne donne pas, viennent de YouTube Music depuis l'ADR 0027. La recherche
  et les pages du catalogue restent anonymes (ADR 0010).
- L'envoi des écoutes à l'historique YouTube (US-STATS-01) reste impossible par cette voie :
  aucune API officielle ne l'écrit. Les statistiques s'appuient sur l'historique gardé sur
  l'appareil ([stats.md](../conventions/stats.md)) ; US-STATS-01 est à revoir au jalon 0.6.
- La bibliothèque (titres de playlists, titres aimés) est une donnée personnelle : chiffrée
  sur l'appareil, invisible des autres comptes, supprimée avec l'espace ; le registre et la
  cartographie RGPD le notent.
