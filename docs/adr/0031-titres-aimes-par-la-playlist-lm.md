# ADR 0031 — Titres aimés lus dans la playlist « J'aime » de YouTube Music

- Statut : accepté
- Date : 2026-12-27
- Remplace en partie : [ADR 0018](0018-bibliotheque-par-l-api-youtube-data.md) (source des
  titres aimés)

## Contexte

L'ADR 0018 lisait les titres aimés avec `videos.list` (`myRating=like`), puis gardait la
catégorie Musique (`10`). Sur un compte réel, l'app ne montrait que 221 titres aimés pour
plus de 900 sur YouTube Music. Mesure faite le 27/12/2026 sur ce compte, en ne journalisant
que des nombres :

| Lecture | Résultat |
|---|---|
| `videos.list`, `myRating=like` | 984 vidéos : Google ne rend plus de page suivante après la 20ᵉ, même avec une limite de 5 000 |
| … dont catégorie Musique | 221 ; le reste en Divertissement (201), Jeux vidéo (165), Science et techno (87), etc. |
| `playlistItems.list`, playlist `LL` | 4 989 vidéos aimées sur YouTube |
| `playlistItems.list`, playlist `LM` | 940 titres, lus jusqu'à la dernière page |

Deux causes donc : `myRating=like` s'arrête vers 1 000 vidéos, toutes plateformes
confondues, et le filtre de catégorie écarte des titres aimés sur YouTube Music (clips
classés hors Musique par leur chaîne).

## Décision

- Les titres aimés sont ceux de la playlist **`LM`**, la playlist « J'aime » de YouTube
  Music, propre au propriétaire du jeton. Ils sont lus comme une playlist
  (`playlistItems.list`, puis `videos.list` par page pour les durées), sans filtre de
  catégorie, dans l'ordre de la playlist (du plus récent au plus ancien) ; 5 000 au plus
  (100 pages de 50).
- Un titre que YouTube ne sert plus (supprimé, privé) est omis, comme dans une playlist.
- **Repli** : si Google ne connaît pas `LM` (404) ou qu'elle est vide (compte sans YouTube
  Music), le serveur garde la lecture de l'ADR 0018 : `videos.list` (`myRating=like`),
  catégorie Musique.
- La lecture des titres d'une playlist est partagée entre la page de playlist et les titres
  aimés (`youtube_playlist_items.py`).
- L'app attend la bibliothèque 2 minutes, comme une playlist (ADR 0025).

## Conséquences

- Les titres aimés de l'app sont ceux de YouTube Music, quelle que soit la catégorie
  YouTube de la vidéo ; les vidéos aimées sur YouTube seulement n'y sont plus.
- Coût : 2 unités par page de 50 titres aimés (titres et durées), soit environ 40 pour
  940 titres et 200 au plus, sur 10 000 par jour ; le repli coûte au plus 100 de plus.
- `LM` n'est pas documentée par l'API YouTube Data : si Google cessait de la servir, le
  repli prendrait le relais sans panne, avec ses limites.
- Un like envoyé par l'app passe par `videos.rate` (ADR 0018) : qu'il apparaisse dans `LM`
  est à vérifier sur appareil (REC-LIBRARY-024).
- Aucune donnée nouvelle : mêmes champs, rien n'est conservé ni journalisé par le serveur.
