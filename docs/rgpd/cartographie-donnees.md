# Cartographie des données

Où passent les données personnelles (version 0.4). Mise à jour avec le
[registre](registre-traitements.md).

```text
 Appareil (app)                       Serveur du projet (UE)              Google
 ─────────────────────                ───────────────────────             ──────────────────
 Stockage sécurisé :                  Sans état : rien n'est stocké       OAuth (code appareil,
  - jetons OAuth                      sauf journaux techniques (T4)        jetons)
  - nom + id de chaîne                                                     YouTube Data API
                                                                           (identité du compte,
                                                                            bibliothèque)
                                                                           tokeninfo (vérif. jeton)
                                                                          YouTube Music
                                                                           (recherche sans compte)
   ── POST /v1/auth/device-code ──▶  ── relais ──────────────────────▶
   ── POST /v1/auth/token ───────▶   ── relais (secret client ajouté) ─▶
   ── POST /v1/auth/refresh ─────▶   ── relais ──────────────────────▶
   ── GET /v1/me (Bearer) ───────▶   ── relais ──────────────────────▶
   ── GET /v1/library (Bearer) ──▶   ── relais ──────────────────────▶
   ── POST /v1/library/playlists ▶   ── relais (clé gardée 24 h) ──────▶
   ── PUT …/image (Bearer) ──────▶   ── relais ──────────────────────▶
   ── GET /v1/search (Bearer, q) ─▶   ── jeton → tokeninfo ─────────────▶
                                     ── texte seul, sans compte ───────▶   YouTube Music
   ── POST /v1/auth/revoke ──────▶   ── relais (sans secret) ─────────▶   (déconnexion)
   ◀──── jetons, nom et id de chaîne ─────────────────────────────────
```

| Donnée | Créée par | Stockée | Transite par | Jamais |
|---|---|---|---|---|
| Jetons OAuth | Google | appareil (stockage sécurisé), effacés à la déconnexion puis révoqués chez Google | serveur (HTTPS), sans y être gardée | dans une URL, un journal, `shared_preferences` |
| Nom et id de chaîne | Google | appareil (stockage sécurisé) | serveur (HTTPS) | dans un journal |
| Base de l'espace du compte | app | dossier privé de l'app, `spaces/<SpaceId>/space.sqlite`, chiffrée (ADR 0006) | — | en clair, ou lisible depuis un autre compte |
| Sel de l'appareil, clés d'espaces | app | stockage sécurisé | — | dans un fichier ordinaire |
| Adresse IP | réseau | journaux serveur, tronquée, 30 jours | — | complète dans un journal |
| Texte recherché (ou en cours de saisie, pour les suggestions) | utilisateur | nulle part côté serveur ; les suggestions ne sont pas gardées ; sur l'appareil, les 10 dernières recherches dans la base chiffrée de l'espace du compte (texte seul, effaçables, supprimées avec l'espace ; web : en mémoire le temps de la session) ; leurs résultats dans la même base chiffrée, avec le moment où ils ont été obtenus, pour les rouvrir sans réseau même après une relance de l'app : servis 30 minutes au plus, effacés passé ce délai (dès la recherche suivante ou au lancement de l'app), avec la recherche, avec tout l'historique ou avec l'espace (web : en mémoire le temps de la session) | serveur (HTTPS), puis YouTube Music sans identifiant de compte | dans un journal, une erreur, avec le jeton chez YouTube Music |
| Pages album et artiste ouvertes (identifiant, langue, contenu public du catalogue, heures d'obtention et d'ouverture) | utilisateur | nulle part côté serveur ; sur l'appareil, les 10 dernières ouvertes dans la base chiffrée de l'espace du compte, la plus ancienne remplacée à chaque nouvelle page, supprimées avec l'espace (web : en mémoire le temps de la session ; ADR 0017) | serveur (HTTPS), puis YouTube Music sans identifiant de compte | dans un journal, une erreur, avec le jeton chez YouTube Music |
| Bibliothèque du compte (playlists : identifiant, titre, nombre de titres, visibilité, pochette ; titres aimés de musique, description et titres des playlists ouvertes et titres aimés, plus aimés, ou ajoutés à une playlist, retirés ou déplacés, pas encore envoyés : identifiant, titre, chaîne, durée, pochette ; dates de synchronisation et de modification) | Google (compte YouTube de l'utilisateur) | nulle part côté serveur ; sur l'appareil, dans la base chiffrée de l'espace du compte, remplacée à chaque synchronisation, supprimée avec l'espace ; une playlist ouverte est oubliée quand elle n'existe plus ou quitte la bibliothèque (web : en mémoire le temps de la session ; ADR 0018) | Google → serveur (HTTPS, jeton de l'utilisateur dans l'en-tête) → appareil | dans un journal, une erreur ; lisible depuis un autre compte |
| Identifiants des titres aimés et des titres des playlists ouvertes, puis de leurs artistes, envoyés pour connaître leur album, leurs artistes et la photo de ceux-ci (ADR 0027) | serveur, depuis la bibliothèque lue chez Google | serveur : en mémoire, les crédits de chaque titre (artistes, album) et la photo de chaque artiste une semaine au plus, 20 000 titres et 5 000 artistes, sans lien avec le compte, oubliés au redémarrage ; appareil : album et artistes (avec leur photo) gardés avec chaque titre, dans la base chiffrée de l'espace | serveur → YouTube Music (ytmusicapi, HTTPS, sans compte ni cookie de l'utilisateur) | dans un journal ; avec le jeton ou l'identité de l'utilisateur ; lisible depuis un autre compte |
| Playlist créée ou modifiée sur l'appareil (nom, description, visibilité, image) ou supprimée (nom) | utilisateur | sur l'appareil, dans la file d'envoi de la base chiffrée de l'espace du compte jusqu'à son envoi, l'image sans ses métadonnées (EXIF, XMP, textes) ; l'image ensuite gardée dans la même base pour la montrer, oubliée quand la playlist quitte la bibliothèque ou avec l'espace ; sur le serveur, la clé de création et la playlist créée (identifiant, nom, visibilité) 24 heures au plus en mémoire, oubliées au redémarrage, sans lien avec le compte ; l'image n'est jamais gardée par le serveur ; une modification ou une suppression n'est que relayée (web : en mémoire le temps de la session ; ADR 0022 et 0023) | appareil → serveur (HTTPS, jeton dans l'en-tête) → Google (API YouTube Data v3) | dans un journal, une erreur ; une métadonnée de l'image |
| Albums et artistes enregistrés (identifiant, titre, artistes d'un album, pochette, heure d'enregistrement ; US-LIBRARY-03) | utilisateur | nulle part côté serveur ; sur l'appareil, dans la base chiffrée de l'espace du compte, jusqu'à ce que l'utilisateur les retire, supprimés avec l'espace (web : en mémoire le temps de la session) | — (jamais envoyés) | dans un journal, une erreur ; lisible depuis un autre compte |
| Pochettes affichées (images des titres, albums, artistes et playlists consultés) | Google (serveurs d'images) | appareil, dossier de cache de l'app (`flutter_cache_manager`, clé `artwork`), non chiffré, exclu des sauvegardes : 600 images au plus, oubliées après 60 jours sans être revues, et toutes effacées à la déconnexion, au changement de compte et au lancement sans compte connecté (ADR 0026) ; web : cache du navigateur | appareil → Google (téléchargement, sans jeton) | sur le serveur ; dans un journal ; visibles d'un autre compte |
| Titre écouté et titres voisins de la file, préparés d'avance (identifiants de vidéo) | utilisateur | appareil : la file de lecture en mémoire, oubliée à la déconnexion ou au changement de compte ; son point de reprise (titres de la file avec titre, artistes, pochette, durée ; titre en cours ; position) dans la base chiffrée de l'espace du compte, un seul, remplacé à chaque enregistrement, supprimé avec l'espace, jamais d'adresse de flux (web : en mémoire le temps de la session) ; serveur : la résolution du flux reste en mémoire une heure au plus, par titre, sans lien avec le compte ni l'IP | appareil → serveur (HTTPS, jeton dans l'en-tête), puis serveur → YouTube avec l'IP du serveur, sans compte ni cookie (ADR 0011) | dans un journal (le journal d'accès n'écrit que `/v1/streams/{videoId}`) ; une adresse de flux enregistrée ; dans une URL avec le jeton |
| Titre en cours (titre, artiste, pochette) dans les contrôles du système | app | session média du système le temps de la lecture ; pochette téléchargée dans le cache de l'app (`flutter_cache_manager`), vidé à la déconnexion et au changement de compte (ADR 0012) | appareil → Google (téléchargement de la pochette, sans jeton) | sur le serveur ; dans un journal |
| Réglages de l'appareil (langue, thème, animations réduites ; qualité audio en Wi-Fi et en données mobiles) | utilisateur | appareil, préférences de la plateforme (`shared_preferences`), pour tous les comptes, sans lien avec un compte ; gardés tant que l'app est installée (ADR 0014, 0016) | — | sur le serveur ; avec un secret ou une donnée de compte |

Aucune donnée d'écoute n'existe encore (statistiques prévues en 0.6).
