# ADR 0010 — Recherche anonyme dans YouTube Music, jeton vérifié auprès de Google

- Statut : accepté
- Date : 2026-12-10

## Contexte

US-SEARCH-01 demande de chercher des titres, albums, artistes et playlists. L'ADR 0001
prévoyait d'interroger YouTube Music avec `ytmusicapi` (1.12.4, licence MIT) et le jeton OAuth
de l'utilisateur ([sources-donnees.md](../conventions/sources-donnees.md)).

Essais du 10/12/2026 avec un vrai jeton du client « TV et appareils à saisie limitée » du
projet (portée `youtube`) :

| Appel | Résultat |
|---|---|
| Recherche `ytmusicapi`, client web YouTube Music (`WEB_REMIX`), jeton OAuth | 400 « Request contains an invalid argument » |
| Même recherche, sans compte | 200, catalogue YouTube Music complet |
| Recherche avec le client TV (`TVHTML5` 7.x) et le jeton | 200, mais tout YouTube : vidéos et chaînes, aucun album ni playlist, réponse de 1,3 Mo |
| Titres likés et playlists de la bibliothèque, client TV 7.x | 200 |
| Historique et page d'album, client TV 7.x | 400 |
| Recherche de l'API YouTube Data v3 | 200, vidéos seulement, 100 unités de quota sur 10 000 par jour |

L'API interne de YouTube Music refuse les jetons OAuth depuis août 2025
([ytmusicapi#813](https://github.com/sigma67/ytmusicapi/issues/813), ouvert). Le mainteneur
y voit une restriction volontaire de Google, recommande l'authentification par cookies du
navigateur et n'intégrera pas de contournement. Les cookies expirent en 24 à 48 h et sont
liés à l'adresse IP ([ytmusicapi#962](https://github.com/sigma67/ytmusicapi/issues/962)) :
inutilisables pour une app grand public.

## Décision

- **La recherche est anonyme.** Le serveur interroge YouTube Music sans compte, via
  `ytmusicapi` : une instance et une session HTTP neuves par requête, pour que les cookies de
  visiteur ne passent jamais d'un utilisateur à l'autre. Délai de 10 s. Les résultats ne sont
  donc pas personnalisés.
- **La connexion reste obligatoire** (CLAUDE.md, règle 9). `GET /v1/search` exige le jeton
  de l'utilisateur et le fait vérifier par `tokeninfo` de Google avant de chercher :
  - le jeton doit être émis pour le client OAuth du projet (`aud`) avec la portée `youtube` ;
  - un jeton d'une autre app ou inconnu de Google donne 401 `token_rejected` ;
  - `tokeninfo` ne consomme pas de quota YouTube, et le jeton lui est envoyé dans le corps
    d'un POST, jamais dans une URL ;
  - sans client OAuth configuré, rien ne peut être vérifié : 503 `oauth_not_configured`.
- Le texte recherché n'est journalisé nulle part : le journal d'accès ignore la query string
  (ADR 0005) et les erreurs ne le citent pas.
- Les résultats bruts sont validés à la frontière (identifiants, URL de pochette HTTPS chez
  Google seulement) ; un résultat invalide ou d'un genre non géré (podcast, profil) est ignoré.

## Conséquences

- Une seule recherche par requête de l'app, aucune donnée de compte envoyée à YouTube Music.
- Les fonctions du compte (bibliothèque, likes, playlists, jalon 0.4) ne peuvent pas passer
  par `ytmusicapi` avec le jeton OAuth. Pistes vérifiées le 10/12/2026, à trancher dans un ADR
  dédié avant le jalon 0.4 :
  - client TV `TVHTML5` 7.x avec le jeton : likes et bibliothèque répondent (format TV à
    décoder, version du client à maintenir, non officiel) ;
  - API YouTube Data v3 : playlists et likes, officielle, soumise au quota.
- L'historique YouTube n'est accessible par aucune de ces voies : les statistiques
  (US-STATS-01) s'appuient sur les écoutes enregistrées par l'app sur l'appareil, comme le
  prévoit déjà [stats.md](../conventions/stats.md). L'envoi des écoutes à l'historique
  YouTube (`add_history_item`, même fichier) est aussi à revoir dans l'ADR du jalon 0.4.
- Si YouTube Music accepte de nouveau les jetons OAuth, la recherche pourra redevenir
  personnalisée en changeant seulement l'adaptateur `YTMusicCatalog`.
