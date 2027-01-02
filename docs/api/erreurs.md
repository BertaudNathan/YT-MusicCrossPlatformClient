# Erreurs de l'API

Toutes les erreurs de l'API `/v1` sont des réponses `application/problem+json`
([RFC 9457](https://www.rfc-editor.org/rfc/rfc9457)), décrites dans le contrat
[openapi.json](openapi.json) ([ADR 0007](../adr/0007-contrat-openapi-ecrit-d-abord.md)) :

```json
{
  "type": "https://github.com/BertaudNathan/YT-MusicCrossPlatformClient/blob/develop/docs/api/erreurs.md#no_channel",
  "title": "No YouTube channel",
  "status": 409,
  "code": "no_channel"
}
```

- `type` : lien vers la section de cette page qui décrit l'erreur.
- `title` : résumé en anglais, identique pour toutes les occurrences d'un même `code`.
- `status` : code HTTP de la réponse.
- `detail` (facultatif) : précision propre à l'occurrence, jamais de donnée personnelle ni de
  valeur reçue.
- `code` : identifiant stable, en snake_case, à tester par l'app (ne jamais analyser `title`).

Un `code` n'est jamais renommé ni réutilisé pour un autre sens dans `/v1`. Toutes les
réponses portent `Cache-Control: no-store`.

## invalid_request

**422.** Le corps ou un paramètre de la requête est absent, n'est pas du JSON, ou ne respecte
pas le contrat (champ manquant, inconnu, trop long, caractères refusés). La liste `errors`
désigne chaque champ du corps refusé par un pointeur JSON
([RFC 6901](https://www.rfc-editor.org/rfc/rfc6901)), et chaque paramètre de requête ou
d'en-tête par son nom :

```json
{ "errors": [{ "pointer": "#/deviceCode", "detail": "Field required" }] }
{ "errors": [{ "parameter": "q", "detail": "Field required" }] }
```

Les valeurs reçues ne sont jamais recopiées. Côté app : erreur de programmation, à corriger.

## missing_token

**401**, avec `WWW-Authenticate: Bearer`. L'en-tête `Authorization: Bearer <jeton>` est absent
ou mal formé ; Google n'est pas appelé.

## token_rejected

**401**, avec `WWW-Authenticate: Bearer error="invalid_token"`. Google refuse le jeton d'accès
(expiré ou révoqué). Côté app : rafraîchir le jeton, puis réessayer.

## refresh_rejected

**401**, avec `WWW-Authenticate: Bearer error="invalid_token"`. Google refuse le jeton de
rafraîchissement (révoqué, mot de passe changé). Côté app : session expirée, reconnexion
nécessaire sans perte de données (US-AUTH-06).

## no_channel

**409.** Le compte Google n'a pas de chaîne YouTube : il ne peut pas être identifié.

## playlist_refused

**409.** YouTube refuse d'écrire la playlist : le compte a déjà le nombre maximal de
playlists, le nom est refusé, la playlist est pleine, elle est triée automatiquement
(ses titres ne peuvent pas être déplacés), ou le compte ne peut ni modifier ni supprimer cette
playlist. Côté app : la modification est marquée en échec dans « Modifications à
synchroniser », sans nouvel essai.

## image_refused

**409.** L'image d'une playlist est refusée : son type n'est ni PNG ni JPEG, ou ne correspond
pas à ses premiers octets, elle dépasse 2 Mio, elle n'est pas carrée, ou YouTube n'autorise
pas cette chaîne à personnaliser ses images. La playlist, elle, existe. Côté app : l'image
n'est pas renvoyée.

## not_found

**404.** Aucune route ne correspond au chemin demandé, l'album ou l'artiste demandé
(`/v1/albums/{albumId}`, `/v1/artists/{artistId}`) est inconnu de YouTube Music, ou la
playlist demandée (`/v1/playlists/{playlistId}`) n'existe pas ou n'est pas visible par le
compte, ou le titre à aimer (`/v1/library/liked-tracks/{videoId}`) ou à ajouter à une playlist
(`/v1/playlists/{playlistId}/tracks/{videoId}`) n'existe plus, ou le titre à déplacer
(`…/position`) ou celui qui doit le précéder n'est plus dans la playlist. Côté app :
message « introuvable », sans nouvel essai ; une modification en attente d'envoi est marquée
en échec.

## track_unavailable

**404.** YouTube ne sert pas ce titre : vidéo inexistante, retirée, privée, bloquée dans le
pays du serveur, ou sans flux dans le format demandé (`container=mp4`). Côté app : message
« Ce titre ne peut pas être lu », puis titre suivant.

## range_not_satisfiable

**416.** La plage `Range` demandée commence après la fin du fichier ; l'en-tête
`Content-Range: bytes */<taille>` donne la taille du fichier.

## method_not_allowed

**405.** La route existe mais n'accepte pas cette méthode HTTP.

## oauth_unavailable

**502.** Google ne répond pas, ou répond de façon inattendue. Côté app : réessayer plus tard ;
hors-ligne, la session reste valide.

## youtube_unavailable

**502.** YouTube ne répond pas, refuse le flux, bloque le serveur ou répond de façon
inattendue (yt-dlp à mettre à jour). Côté app : message, puis titre suivant.

## youtube_blocked

**503**, avec `Retry-After` (secondes). YouTube refuse ce serveur, qui lui a trop demandé : tous
les titres échoueraient. Le serveur ne lui demande plus rien pendant cette durée (ADR 0041) ; les
titres qu'il a déjà résolus ou gardés restent lisibles. Côté app : message, lecture arrêtée sans
essayer les titres suivants, téléchargements remis à plus tard.

## oauth_not_configured

**503.** Le client OAuth du serveur n'est pas configuré (variables `YTM_OAUTH_CLIENT_ID` et
`YTM_OAUTH_CLIENT_SECRET` absentes). Erreur de déploiement.

## internal_error

**500.** Erreur inattendue du serveur. La réponse ne donne aucun détail ; seul le type de
l'exception est journalisé.
