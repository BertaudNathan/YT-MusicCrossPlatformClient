# ADR 0027 — Album et artistes des titres du compte, avec leur photo

- Statut : accepté
- Date : 2026-12-26

## Contexte

Les titres aimés et ceux des playlists viennent de l'API YouTube Data (ADR 0018), qui ne donne
que le nom de la chaîne d'une vidéo : ni l'identifiant de son album, ni celui de ses artistes.
Leur menu « ⋮ » ne proposait donc jamais « Voir l'album » ni « Voir l'artiste », et le nom de
l'artiste n'ouvrait rien, à la différence des résultats de recherche et des pages du catalogue
(US-LIBRARY-05).

YouTube Music connaît ces liens. `get_watch_playlist(videoId, limit=1)` de ytmusicapi, sans
compte (ADR 0010), rend la file de lecture d'un titre, qui commence par lui avec ses artistes
(et leur chaîne `UC…`) et son album (`MPREb_…`) ; un clip n'a pas d'album. Il n'existe pas de
lecture groupée : une requête par titre, environ 0,7 seconde.

## Décision

- **À la synchronisation** : `GET /v1/library` et `GET /v1/playlists/{playlistId}` donnent
  à chaque titre ses artistes de YouTube Music (avec `artistId`) et son album (`albumTitle`,
  `albumId`) quand le serveur les connaît ([openapi.json](../api/openapi.json), version 1.2.0, avec la photo des artistes).
  À défaut, l'artiste reste le nom de la chaîne, sans identifiant, et l'album `null`.
- **Photo des artistes** : chaque artiste qui a une page reçoit sa photo (`artwork` de
  `AccountArtistCredit`), lue par `get_artist` (une requête par artiste, une fois pour tous
  les titres où il apparaît), pour la fenêtre « Voir les artistes ». L'app n'a ainsi aucune
  requête à faire pour l'afficher.
- **Serveur** (`CreditTracks`, sur deux `KeptLookup`) : les requêtes partent en parallèle,
  huit à la fois, en anglais (les noms ne se traduisent pas). La réponse attend au plus
  5 secondes pour les crédits, puis 5 pour les photos, bien moins que les 20 secondes que
  l'app laisse à la bibliothèque : ce qui arrive après est gardé pour la synchronisation
  suivante. Gardés en mémoire une semaine : crédits de 20 000 titres, photos de
  5 000 artistes au plus (une photo absente est gardée aussi), sans lien avec le compte qui
  les a demandés ; une clé demandée par deux synchronisations à la fois n'est demandée
  qu'une fois. Un échec n'est pas gardé : le titre est
  redemandé la fois suivante. Une réponse incomprise ne donne aucun crédit ; un identifiant mal
  formé est oublié, le nom gardé.
- **App** : l'album est gardé avec chaque titre aimé et chaque titre de playlist (schéma 12,
  colonne `album` de `liked_tracks` et `playlist_tracks`, en JSON comme les artistes, qui
  gardent leur photo), et identifiants et photos sont revalidés à chaque lecture. Les titres
  en attente d'envoi et la file de lecture les gardent aussi, et les téléchargements à venir
  les garderont ([offline.md](../conventions/offline.md)). Quand plusieurs artistes ont une
  page, le menu propose « Voir les artistes » : une fenêtre, une ligne par artiste avec sa
  photo ronde et son nom. Le menu d'un titre propose alors « Voir l'album » et « Voir l'artiste », et ses
  artistes s'ouvrent d'un clic sur leur nom, comme partout ailleurs.

## Conséquences

- Une grande bibliothèque se complète en plusieurs synchronisations : environ 50 titres et
  autant d'artistes par synchronisation à froid, puis tous d'un coup une fois connus du
  serveur. Un artiste sans photo connue montre un pictogramme. Un redémarrage du
  serveur oublie ce qu'il savait.
- Le serveur envoie à YouTube Music, sans compte ni cookie de l'utilisateur, l'identifiant de
  chaque titre aimé et de chaque titre de playlist ouverte, puis de leurs artistes. YouTube apprend quels titres sont
  demandés depuis le serveur, pas par qui ; le registre RGPD (T8) le note.
- Jusqu'à mille requêtes anonymes pour une bibliothèque complète à froid : si YouTube Music
  limite le serveur, les titres restent sans liens, sans autre effet.
- Sans réseau, les liens gardés restent ; la page ouverte suit US-LIBRARY-05 (page gardée,
  sinon message clair).
