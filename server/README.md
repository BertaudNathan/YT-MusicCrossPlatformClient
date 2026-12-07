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
uv run uvicorn ytmusic_server.api.main:app --reload --no-server-header
```

## Endpoints actuels

| Méthode | Chemin | Réponse |
|---|---|---|
| GET | `/v1/health` | `{"status": "ok"}` |
| GET | `/v1/info` | `{"version": "0.1.0", "apiVersion": "v1"}` |

Schéma OpenAPI : `/openapi.json` (documentation interactive sur `/docs` en local).
