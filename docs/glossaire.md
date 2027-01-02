# Glossaire (langage ubiquitaire)

Termes métier utilisés dans le code (en anglais) et la documentation. Un nouveau terme est
ajouté ici dans la PR qui l'introduit ([CLAUDE.md](../CLAUDE.md) §4).

| Terme | Définition |
|---|---|
| **Account** | Compte YouTube Music connecté (compte Google ou compte de marque). Un seul actif à la fois. |
| **AccountSpace** | Espace local d'un compte sur l'appareil : base chiffrée et dossier de téléchargements, identifiés par un HMAC sans identité en clair. Verrouillé, pas supprimé, à la déconnexion. |
| **Album** | Ensemble de titres publié par un ou plusieurs artistes. |
| **Artist** | Artiste ou groupe crédité sur des titres. |
| **AuthState** | État de connexion : `Unknown`, `Unauthenticated`, `Authenticated`, `SessionExpired`. |
| **Catalog** | Catalogue public de YouTube Music (titres, clips, albums, artistes, playlists), consulté sans compte (ADR 0010). |
| **ConnectivityStatus** | Accès réel au serveur, confirmé par une sonde (`GET /v1/health`), et pas seulement présence d'un réseau : `online` ou `offline` (ADR 0020). |
| **AudioQuality** | Débit audio demandé au relais : basse (~50 kbit/s), normale (~70 kbit/s en Opus), haute (le meilleur servi). `AudioQualityChoices` en garde une pour le Wi-Fi et une pour les données mobiles, communes à tous les comptes de l'appareil (ADR 0016). |
| **DisplaySettings** | Réglages d'affichage de l'appareil, communs à tous les comptes : langue choisie (ou celle du système), thème (`ThemeChoice` : système, clair, sombre, contraste élevé), animations réduites. Lus avant le premier écran (ADR 0014). |
| **Download** | Titre téléchargé et chiffré, lisible uniquement par l'app, rattaché à un `AccountSpace`. |
| **DownloadBatch** | Lot de `Download` suivis ensemble par la notification d'avancement : les titres demandés tant qu'un d'eux attend encore ; demandés après sa fin, ils en ouvrent un nouveau (ADR 0030). |
| **DownloadQuota** | Place que les `Download` d'un compte peuvent occuper sur l'appareil ; atteinte, un nouveau titre remplace les moins récemment écoutés (US-OFFLINE-04, ADR 0032). |
| **KeptLibrary** | `Library` gardée dans l'`AccountSpace`, telle qu'à sa dernière synchronisation ; l'interface la lit toujours là, même sans réseau (US-OFFLINE-01). |
| **Library** | Bibliothèque du compte : playlists, albums, artistes et titres aimés. Playlists et titres aimés viennent de l'API YouTube Data (ADR 0018) ; albums et artistes enregistrés restent sur l'appareil. |
| **LikedTrack** | Titre aimé du compte sur YouTube Music (playlist « J'aime »), lisible ; l'API YouTube Data ne donne ni son album ni la page de son artiste. |
| **LockedSpace** | `AccountSpace` d'une autre session, vu depuis le compte connecté : dernière utilisation et taille, jamais à qui il est (US-PRIVACY-07). |
| **SpaceId** | Identifiant d'un `AccountSpace` : HMAC-SHA256 de l'identifiant de chaîne avec un sel propre à l'appareil ; nom du dossier de l'espace, ne révèle pas le compte. |
| **SpaceKey** | Clé de 256 bits qui chiffre la base d'un `AccountSpace`, gardée dans le stockage sécurisé du système. |
| **ListeningEvent** | Une écoute enregistrée localement : titre, artistes, début, durée réellement écoutée. Aucune donnée d'appareil, de lieu ou de compte. |
| **ListeningScope** | Écoutes visées par une suppression : une seule, celles d'une année, celles d'avant une année, ou toutes. |
| **ListeningRetention** | Durée de conservation des écoutes d'un compte, en années civiles, celle en cours comprise : 1, 2 (par défaut) ou 5 (US-PRIVACY-05). |
| **PlaylistEdit** | Modification ou suppression d'une playlist du compte, ou titre ajouté, retiré ou déplacé, sur l'appareil, appliqués tout de suite et en attente d'envoi (`PendingChange` ; US-PLAYLIST-02 à 04, ADR 0023 à 0025). |
| **Lyrics** | Paroles d'un titre, ligne par ligne, avec la mention de leur source ; une ligne vide sépare deux couplets. Demandées à YouTube Music sans compte, puis à LRCLIB s'il ne les a pas ou ne les a pas minutées (ADR 0039). Minutées (« timed »), chaque ligne a son début et elles suivent la musique (US-LYRICS-01, 02). Gardées avec un titre téléchargé (US-LYRICS-03, ADR 0040). |
| **PlaylistRearrangement** | Brouillon des titres d'une playlist en mode édition : lignes choisies, déplacées et retirées, enregistrées d'un coup (US-PLAYLIST-03, ADR 0025). |
| **PlaylistRow** | Ligne d'une playlist : un titre et, s'il est connu, l'identifiant que YouTube donne à sa ligne, qui distingue les copies d'un même titre (US-PLAYLIST-03, ADR 0025). |
| **PendingPlaylist** | Playlist créée sur l'appareil, pas encore enregistrée par le compte : un `PendingChange` dont la clé d'idempotence évite une double création au rejeu (US-PLAYLIST-01, ADR 0022). |
| **PendingChange** | Modification faite localement et en attente d'envoi au serveur (outbox). Idempotente. Une nouvelle modification du même élément remplace celle pas encore envoyée ; refusée pour de bon, elle reste visible, marquée en échec (ADR 0019). |
| **PlaybackSession** | Lecture en cours : titre, position, état, file d'attente. Synchronisable entre appareils. |
| **Playlist** | Liste ordonnée de titres créée par un utilisateur ou par YouTube. |
| **PlaylistDetails** | `Playlist` ouverte depuis la `Library` : sa description et ses titres lisibles, dans son ordre, gardés dans l'`AccountSpace` tels qu'à sa dernière synchronisation (US-PLAYLIST-06). |
| **QualifiedPlay** | Écoute qui compte : au moins 30 s écoutées, ou le titre entier s'il dure moins. Seules celles-ci sont envoyées à YouTube et comptent dans les tops de titres. |
| **Queue** | File d'attente de lecture (`PlaybackQueue`) : des titres et celui en cours. Depuis la recherche, les titres et clips des résultats, à partir de celui touché ; « lire ensuite » insère après le titre en cours, « ajouter à la file » à la fin. Un même titre peut y figurer plusieurs fois (`QueueEntry`). Aléatoire : seuls les titres à venir sont mélangés, l'ordre d'origine est gardé pour revenir en arrière. Répétition (`PlaybackRepeat`) : aucune, la file, le titre. Vit en mémoire ; seul son `ResumePoint` est enregistré. |
| **Radio** | Titres proches d'un titre ou d'un artiste, choisis par YouTube Music sans connaître le compte : 50 au plus, chacun une fois ; celle d'un titre commence par lui. Remplace la `Queue` (US-HOME-02), ou la prolonge quand elle est finie (US-QUEUE-05). |
| **RecentSearches** | Les 10 dernières recherches d'un compte, gardées dans son `AccountSpace` (texte seul), effaçables une à une ou toutes. |
| **SearchQuery** | Texte recherché, validé : 1 à 200 caractères visibles, sans caractère de contrôle. Jamais journalisé. |
| **SearchResult** | Résultat d'une recherche dans le `Catalog` : titre ou clip, album, artiste ou playlist, dans l'ordre de pertinence de YouTube Music. |
| **SearchSuggestion** | Recherche proposée pendant la saisie : une recherche récente du compte qui commence pareil, ou une suggestion de YouTube Music. 10 au plus, sans doublon (US-SEARCH-02). |
| **ResumePoint** | Point de reprise de la lecture d'un compte : la file, le titre en cours et la position dans ce titre. Gardé dans son `AccountSpace`, un seul, remplacé à chaque enregistrement ; restauré en pause au lancement (US-PLAYER-06). |
| **Retrospective** | « Mon année en musique » : minutes écoutées, top 5 artistes, top 5 titres, calculés sur l'appareil. |
| **StatsKey** | Clé aléatoire de 256 bits qui chiffre le coffre de statistiques ; ne transite jamais par le serveur. |
| **SyncState** | État de synchronisation des données locales avec le serveur (à jour, en attente, en échec). |
| **Track** | Titre musical, identifié par un `TrackId`. Peut avoir un clip vidéo. |
| **SavedItem** | Album ou artiste enregistré dans la `Library`, gardé dans l'`AccountSpace` seulement, sans synchronisation avec le compte (US-LIBRARY-03, ADR 0018). |
| **TrackRating** | Titre aimé, ou plus aimé, sur l'appareil : appliqué tout de suite à la `Library` gardée, envoyé au compte par un `PendingChange` (US-LIBRARY-02). |
| **VaultId** | Identifiant aléatoire du coffre de statistiques chiffré, sans lien avec le compte Google. |
| **YearlyStats** | Statistiques d'une année civile, dans le fuseau local de chaque écoute. |
