# ADR 0022 — Création d'une playlist et de son image

- Statut : accepté
- Date : 2026-12-23

## Contexte

US-PLAYLIST-01 : créer une playlist (nom, description, visibilité, image) depuis la
bibliothèque, même sans réseau ([offline.md](../conventions/offline.md)). Les écritures
passent par la file d'envoi (ADR 0019), qui rejoue une modification tant qu'elle n'est pas
confirmée. Contrairement à « aimer un titre », créer n'est pas idempotent : une réponse
perdue puis rejouée créerait deux playlists, et chaque création coûte 50 unités du quota
de l'API YouTube Data (`playlists.insert`), l'image 50 de plus (`playlistImages.insert`).
YouTube limite le nom à 150 caractères et la description à 5 000, sans balise HTML ;
l'image doit être un PNG ou un JPEG carré (à 5 % près), de 2 Mo au plus selon la page la
plus stricte de la documentation. Une photo de la galerie porte souvent le lieu et la date
de la prise de vue (EXIF).

## Décision

- **Contrat** ([openapi.json](../api/openapi.json)) :
  - `POST /v1/library/playlists`, avec un en-tête `Idempotency-Key` obligatoire (UUID v4
    choisi par l'app). Il renvoie `201` et la playlist (`LibraryPlaylist`, vide, sans
    pochette), ou `409 playlist_refused` (nombre maximal atteint, nom refusé).
  - `PUT /v1/playlists/{playlistId}/image`, avec l'image brute (`image/png` ou
    `image/jpeg`, 2 Mio au plus, type confirmé par ses premiers octets). Il renvoie `204`,
    ou `409 image_refused`. Si la playlist a déjà une image, le serveur la remplace
    (`playlistImages.list`, puis `update`) : l'appel est idempotent et servira aussi à
    US-PLAYLIST-04.
  - Les règles de YouTube (longueurs, balises) sont vérifiées à la frontière, par l'app et
    par le serveur.
- **Idempotence côté serveur** : `CreatePlaylist` retient en mémoire, pour chaque clé, la
  playlist créée (identifiant, nom, visibilité), 24 heures, 10 000 clés au plus (les plus
  anciennes oubliées d'abord). Un rejeu avec la même clé renvoie cette playlist sans
  rappeler YouTube. Un échec n'est pas retenu.
- **Côté app** : la création est un `PendingChange` `playlist.create`, dont la cible est la
  clé et le détail la playlist (image en base64). Elle reste dans la base chiffrée de
  l'espace du compte jusqu'à son envoi. Elle est montrée en tête des playlists,
  « Pas encore synchronisée », sans page à ouvrir. L'envoi crée la playlist, la garde
  tout de suite dans la bibliothèque de l'appareil, puis envoie l'image. Si l'image
  échoue pour le moment, tout l'envoi est rejoué : la clé renvoie la même playlist. Une
  image refusée n'est plus envoyée, la playlist restant créée.
- **Image gardée sur l'appareil** : dès que la playlist existe, son image est gardée dans
  la base chiffrée de l'espace (schéma 8 : table `playlist_images`), que YouTube l'accepte,
  la refuse ou tarde à la montrer. `playlists.list` donne en effet la vignette du premier
  titre, pas l'image envoyée : sans cela, une playlist créée resterait sans image. La
  bibliothèque, la page de la playlist et la création en attente montrent l'image gardée
  à la place de la pochette de YouTube. Elle est oubliée quand la playlist quitte la
  bibliothèque, et avec l'espace.
- **Recadrage** : l'utilisateur ne choisit pas une image carrée ; l'app la recadre. La photo
  choisie est redressée selon son orientation EXIF et réduite à 2 048 px de côté. Elle est
  montrée dans une zone carrée où la déplacer et zoomer (geste, molette, ou boutons
  « Agrandir » et « Réduire » pour le clavier et les lecteurs d'écran). Le carré gardé
  devient un JPEG neuf (1 200 px de côté au plus, qualité 85), sans aucune métadonnée.
  Le travail se fait hors du fil de l'interface (`compute`), sauf sur le web.
- **Dépendance** : `image` (4.13, MIT, 160/160 points pub, les 6 plateformes, aucune
  vulnérabilité connue dans OSV), déjà tirée par `media_kit`, devient directe. Elle décode,
  redresse, découpe et encode en Dart pur, donc aussi sur Windows et Linux, que ne couvrent
  pas les recadreurs natifs (`image_cropper`).
- **Métadonnées** : en plus du réencodage, l'app retire de l'image, avant de la garder, les
  segments JPEG APP1 et APP3 à APP13, APP15 et les commentaires (EXIF, XMP, IPTC), ainsi que
  les blocs PNG `eXIf`, `tEXt`, `zTXt`, `iTXt` et `tIME`. Elle garde ce qui décide des
  couleurs (JFIF, profil ICC, Adobe). Une image qui ne se décode pas n'est pas recadrée :
  sa validation dit pourquoi elle est refusée.
- **Interface** : « Créer une playlist » dans la barre de la bibliothèque, réduit à « + »
  (libellé gardé pour les lecteurs d'écran) sous `AppSizes.compactWidth`. Le bouton ouvre
  le formulaire partagé avec US-PLAYLIST-04 dans une boîte de dialogue (`showFormDialog`).
  La visibilité se choisit dans une liste (publique, non répertoriée, privée), avec sous
  elle ce que permet celle choisie. Le crayon et la poubelle sont posés sur l'aperçu de
  l'image. Les champs défilent, le bouton de validation reste en vue.
  Un clic ou un toucher en dehors, « Fermer » ou Échap la ferment sans rien créer ; la
  création est annoncée aux lecteurs d'écran.

## Conséquences

- Un rejeu après un redémarrage du serveur, ou plus de 24 heures après la création, peut
  créer une seconde playlist ; une base partagée (Redis) l'éviterait si le serveur passe à
  plusieurs instances.
- Le nom d'une playlist créée reste jusqu'à 24 heures dans la mémoire du serveur, sans
  lien avec le compte ni journalisation (registre, T8).
- Une image volumineuse grossit la base de l'espace (2 Mio au plus, environ 2,7 Mio en
  base64) le temps de l'envoi.
- L'image choisie n'est vue que sur l'appareil où elle a été choisie : un autre appareil
  montre la pochette de YouTube.
- Une image gardée pèse jusqu'à 2 Mio dans la base de l'espace (en pratique quelques
  centaines de Kio : JPEG de 1 200 px).
