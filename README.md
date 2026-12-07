# YT-MusicCrossPlatformClient

Client YouTube Music multiplateforme (web, Windows, macOS, Linux, Android, iOS).

| Dossier | Contenu |
|---|---|
| [`app/`](app/README.md) | client Flutter |
| [`server/`](server/README.md) | serveur Python (FastAPI, `ytmusicapi`) |
| [`docs/`](docs/) | [cahier des charges](docs/cahier-des-charges/README.md), conventions, ADR, [glossaire](docs/glossaire.md), cahier de recette, RGPD |

## Démarrer

1. Installer Flutter (stable), [uv](https://docs.astral.sh/uv/) et Node.js.
2. Activer les hooks Git (format, analyse, métriques, tests, message de commit) :

   ```powershell
   npx lefthook install
   ```

3. Suivre le README de chaque projet. Les règles de travail sont dans [CLAUDE.md](CLAUDE.md)
   et [docs/conventions/](docs/conventions/) ; le flux Git dans
   [git.md](docs/conventions/git.md).
