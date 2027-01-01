# YT-MusicCrossPlatformClient

Client YouTube Music multiplateforme (web, Windows, macOS, Linux, Android, iOS).

| Dossier | Contenu |
|---|---|
| [`app/`](app/README.md) | client Flutter |
| [`server/`](server/README.md) | serveur Python (FastAPI, `ytmusicapi`) |
| [`docs/`](docs/) | [cahier des charges](docs/cahier-des-charges.md), conventions, ADR, [glossaire](docs/glossaire.md), cahier de recette, RGPD |

## Démarrer

1. Installer Flutter (stable), [uv](https://docs.astral.sh/uv/) et Node.js.
2. Activer les hooks Git (format, analyse, métriques, tests, message de commit) :

   ```powershell
   npx lefthook install
   ```

3. Lancer le serveur et l'app en debug (hot reload) en une commande, Windows par défaut :

   ```powershell
   .\dev.ps1
   ```

   Autres plateformes : `-Android`, `-IOS`, `-Web`, `-Linux`, `-MacOS`. Options :
   `-Release` (build release), `-NoServer` (app seule), `-Port 8001`. Le serveur s'ouvre
   dans sa propre fenêtre et s'arrête à la fermeture de l'app ; s'il tournait déjà, il est
   réutilisé et laissé actif. Le serveur lit sa configuration dans `server/.env` (voir
   [server/README.md](server/README.md)) et écrit son journal d'accès dans `server/logs/`.

   **Installer sur un téléphone Android depuis plusieurs ordinateurs.** L'app est signée
   avec la clé de développement de l'ordinateur, et Android refuse de remplacer une app
   signée avec une autre clé. Copier le même `debug.keystore` dans le dossier `.android` de
   son compte sur chaque ordinateur, jamais dans le dépôt. Utiliser `dev.ps1 -Android`
   plutôt que `flutter run`, qui désinstalle l'app et efface ses données quand
   l'installation échoue.

4. Suivre le README de chaque projet. Les règles de travail sont dans [CLAUDE.md](CLAUDE.md)
   et [docs/conventions/](docs/conventions/) ; le flux Git dans
   [git.md](docs/conventions/git.md).
