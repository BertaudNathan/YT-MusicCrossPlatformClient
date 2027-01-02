# ytmusic-server

API serveur du client YouTube Music multiplateforme (FastAPI). Règles du projet :
[CLAUDE.md](../CLAUDE.md) et [sources-donnees.md](../docs/conventions/sources-donnees.md).

## Prérequis

- Python ≥ 3.12
- [uv](https://docs.astral.sh/uv/)

## Commandes (depuis `server/`)

```powershell
uv sync                                   # installe les dépendances (uv.lock)
uv run pytest                             # tests + couverture (seuil 90 %)
uv run ruff check .                       # lint (dont règles de sécurité bandit)
uv run ruff format .                      # formatage
uv run mypy --strict src tests            # typage strict
uv run uvicorn ytmusic_server.api.main:app --reload --no-server-header --no-access-log --log-config logging.json --env-file .env
```

## Configuration

Copier `.env.example` en `.env` (ignoré par Git) et y mettre l'identifiant et le secret du
client OAuth Google « TV et appareils à saisie limitée » ([ADR 0003](../docs/adr/0003-connexion-oauth-par-code-relayee-par-le-serveur.md)).
Sans eux, le serveur démarre mais les routes `/v1/auth/*` et `/v1/search` répondent 503.

### Cache audio (serveur privé)

Désactivé par défaut. Pour que les titres déjà lus démarrent sans attendre YouTube, régler dans
`.env` ([ADR 0033](../docs/adr/0033-cache-audio-d-un-serveur-prive.md)) :

- `YTM_AUDIO_CACHE_MAX_GB` : taille maximale en Go (nombre entier, 0 = pas de cache) ;
- `YTM_AUDIO_CACHE_DIR` : dossier réservé au cache, par exemple `audio-cache`.

Les paroles minutées des titres sont gardées dans le même dossier
([ADR 0040](../docs/adr/0040-paroles-gardees-avec-la-musique.md)) : 20 000 au plus, hors limite de
taille (quelques Ko chacune).

Les titres lus il y a le plus longtemps partent d'abord, et 1 Go reste toujours libre sur le
disque. Le dossier montre quels titres ont été lus : ne pas activer le cache sur un serveur
public. Pour l'effacer, arrêter le serveur et supprimer le dossier. Un seul processus par
dossier (pas de `--workers`).

## Image Docker

Construite depuis `server/` ([ADR 0008](../docs/adr/0008-image-docker-du-serveur.md)) :

```powershell
docker build -t ytmusic-server .
docker run --rm --read-only --cap-drop ALL --security-opt no-new-privileges `
  --env-file .env -v ytmusic-logs:/app/logs -p 127.0.0.1:8000:8000 ytmusic-server
```

L'image ne contient aucun secret : `YTM_OAUTH_CLIENT_ID` et `YTM_OAUTH_CLIENT_SECRET` sont
passés à l'exécution. Derrière le proxy TLS de l'hébergeur, définir `FORWARDED_ALLOW_IPS` sur
son adresse pour journaliser l'IP du client. Le volume `/app/logs` garde le journal d'accès.
Pour le cache audio, ajouter `-v ytmusic-audio:/app/audio-cache` et régler
`YTM_AUDIO_CACHE_DIR=/app/audio-cache`.

## Journaux

Lancé avec `--no-access-log --log-config logging.json`, le serveur écrit une ligne par requête
dans `logs/access.log` : horodatage UTC, IP tronquée (/24 en IPv4, /48 en IPv6), méthode,
route sans query string, code de réponse. Fichier tourné chaque jour, rien n'est gardé
au-delà de 30 jours ([ADR 0005](../docs/adr/0005-journal-acces-serveur-conforme-rgpd.md)).

## Endpoints actuels

| Méthode | Chemin | Réponse |
|---|---|---|
| GET | `/v1/health` | `{"status": "ok"}` |
| GET | `/v1/info` | `{"version": "0.6.0", "apiVersion": "v1"}` |
| POST | `/v1/auth/device-code` | code à afficher : `deviceCode`, `userCode`, `verificationUrl`, `expiresIn`, `interval` |
| POST | `/v1/auth/token` | corps `{"deviceCode"}` → `{"status": "pending" \| "slow_down" \| "denied" \| "expired" \| "granted", "tokens"}` |
| POST | `/v1/auth/refresh` | corps `{"refreshToken"}` → nouveaux jetons, ou 401 `refresh_rejected` |
| POST | `/v1/auth/revoke` | corps `{"token"}` → 204, y compris pour un jeton déjà invalide (déconnexion) |
| GET | `/v1/me` | en-tête `Authorization: Bearer <jeton>` → `{"channelId", "name"}` ; 401 `missing_token` / `token_rejected`, 409 `no_channel` |
| GET | `/v1/search?q=…&filter=all` | en-tête `Authorization: Bearer <jeton>` → `{"query", "filter", "results"}`, 20 résultats au plus (`kind` : `track`, `album`, `artist`, `playlist`) ; `filter` : `all`, `songs`, `videos`, `albums`, `artists`, `playlists` ; langue des libellés selon `Accept-Language` (`fr` ou `en`) |

Les routes `/v1/auth/*` relaient Google sans rien stocker (ADR 0003) ; Google injoignable → 502
`oauth_unavailable`, client OAuth absent → 503 `oauth_not_configured`. `/v1/search` vérifie le
jeton auprès de Google puis cherche dans YouTube Music **sans compte** (résultats non
personnalisés, [ADR 0010](../docs/adr/0010-recherche-anonyme-et-jeton-verifie.md)) ; YouTube
Music injoignable → 502 `oauth_unavailable`. Le texte recherché n'est jamais journalisé.

Contrat : [docs/api/openapi.json](../docs/api/openapi.json), écrit d'abord (ADR 0007) ; le
serveur ne publie pas de schéma généré. Erreurs : `application/problem+json`
([docs/api/erreurs.md](../docs/api/erreurs.md)).
