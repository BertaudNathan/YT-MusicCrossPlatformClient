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
uv run uvicorn ytmusic_server.api.main:app --reload --no-server-header --env-file .env
```

## Configuration

Copier `.env.example` en `.env` (ignoré par Git) et y mettre l'identifiant et le secret du
client OAuth Google « TV et appareils à saisie limitée » ([ADR 0003](../docs/adr/0003-connexion-oauth-par-code-relayee-par-le-serveur.md)).
Sans eux, le serveur démarre mais les routes `/v1/auth/*` répondent 503.

## Endpoints actuels

| Méthode | Chemin | Réponse |
|---|---|---|
| GET | `/v1/health` | `{"status": "ok"}` |
| GET | `/v1/info` | `{"version": "0.1.0", "apiVersion": "v1"}` |
| POST | `/v1/auth/device-code` | code à afficher : `deviceCode`, `userCode`, `verificationUrl`, `expiresIn`, `interval` |
| POST | `/v1/auth/token` | corps `{"deviceCode"}` → `{"status": "pending" \| "slow_down" \| "denied" \| "expired" \| "granted", "tokens"}` |
| POST | `/v1/auth/refresh` | corps `{"refreshToken"}` → nouveaux jetons, ou 401 `refresh_rejected` |
| GET | `/v1/me` | en-tête `Authorization: Bearer <jeton>` → `{"channelId", "name"}` ; 401 `missing_token` / `token_rejected`, 409 `no_channel` |

Les routes `/v1/auth/*` relaient Google sans rien stocker (ADR 0003) ; Google injoignable → 502
`oauth_unavailable`, client OAuth absent → 503 `oauth_not_configured`.

Schéma OpenAPI : `/openapi.json` (documentation interactive sur `/docs` en local).
