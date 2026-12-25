# CI/CD (GitHub Actions)

Un workflow par projet, exécuté seulement quand ses fichiers changent, avec
`working-directory` sur son dossier. Les actions sont épinglées par SHA.

| Workflow | Déclencheurs | Rôle |
|---|---|---|
| `repo.yml` | PR vers `develop`/`main`, push sur `develop`, `release/*`, `hotfix/*` | point d'entrée : `gitleaks`, lint Markdown de `docs/`, détection des dossiers modifiés, appel de `app.yml` si `app/**` change et de `server.yml` si `server/**` change, job `ci-ok` |
| `app.yml` | appelé par `repo.yml` | CI du client Flutter |
| `server.yml` | appelé par `repo.yml` | CI du serveur Python |
| `cache-cleanup.yml` | fermeture d'une PR | supprime les caches de la PR |
| `contract.yml` | planifié quotidien + manuel | tests de contrat YouTube |
| `release.yml` | tag `vX.Y.Z` sur `main` | image du serveur sur GHCR, builds de l'app si `API_BASE_URL` est défini, GitHub Release (ADR 0009) |

## `app.yml`

Sur chaque PR :

1. `dart format --set-exit-if-changed .`
2. `flutter analyze --fatal-infos`
3. Vérification taille des fonctions/fichiers (script `app/tool/check_metrics.dart`)
4. `flutter test --coverage`, les fichiers de test répartis entre trois machines ; le seuil de
   couverture porte sur les trois rapports fusionnés
5. Tests golden et accessibilité
6. `osv-scanner` sur `app/pubspec.lock`
7. Build web + Android (rapide), en même temps que les tests ; builds complets (Windows, Linux, macOS, iOS sur runner macOS)
   sur `develop`, `release/*` et `hotfix/*`

### Durée et caches

- Un job n'en attend un autre que s'il a besoin de son résultat. Seuls les builds complets
  attendent les tests.
- Flutter, les paquets Dart et `uv` sont en cache. Gradle aussi (`~/.gradle`), avec
  `org.gradle.caching` : `develop` l'enregistre, les PR ne font que le lire.
- Le dépôt a 10 Go de cache ; au-delà, GitHub supprime les plus anciens. Les caches d'une PR ne
  servent qu'à elle : `cache-cleanup.yml` les supprime à sa fermeture.

E2E : web (Chrome headless) et Android (émulateur, y compris scénarios réseau coupé) sur
`develop`, `release/*` et `hotfix/*`.

## `server.yml`

`ruff check`, `ruff format --check`, `mypy --strict`, `pytest --cov` + seuil, `pip-audit`,
build de l'image Docker, démarrage durci et scan Trivy ([ADR 0008](../adr/0008-image-docker-du-serveur.md)). Conformité du serveur au contrat
`docs/api/openapi.json` (tests `tests/contract/`, ADR 0007) ; le workflow se déclenche aussi
quand seul le contrat change.

## `contract.yml` (quotidien)

Tests de contrat contre YouTube réel : résolution de flux, endpoints `ytmusicapi` utilisés,
écoute remontée dans l'historique d'un compte de test dédié. Un échec ouvre une issue
automatiquement.

## `release.yml`

Sur tag `vX.Y.Z` posé sur `main` (voir [git.md](git.md)), publication minimale
([ADR 0009](../adr/0009-publication-minimale-des-versions.md)) : vérification du tag et des
versions, image Docker du serveur scannée puis publiée sur GHCR, builds de l'app (web, Android,
Windows, Linux) seulement si la variable de dépôt `API_BASE_URL` (HTTPS) est définie, GitHub
Release avec les notes de la version (`cliff.toml`). Plus tard : builds signés, macOS et iOS,
stores via fastlane.

## Protection des branches

`main` et `develop` : PR obligatoire, workflows requis verts (ceux concernés par les
fichiers modifiés + `repo.yml`), pas de push direct ni de force-push.

Attention : un workflow ignoré par un filtre `paths` reste « en attente » s'il est marqué
requis, ce qui bloque la PR. Pour l'éviter, `app.yml` et `server.yml` sont des workflows
réutilisables (`workflow_call`) appelés par `repo.yml` : celui-ci détecte les dossiers
modifiés (`dorny/paths-filter`), appelle seulement les workflows concernés, puis un job final
`ci-ok` agrège les résultats. `ci-ok` est le **seul check requis** par la protection de branche.

## État de mise en place

En place : `repo.yml`, `cache-cleanup.yml`, `app.yml`, `server.yml` (dont la conformité au contrat
`docs/api/openapi.json` et l'image Docker), `release.yml` (publication minimale), Dependabot (`.github/dependabot.yml`), hooks
`lefthook.yml`.
Décisions : [ADR 0002](../adr/0002-ci-workflows-reutilisables.md).

À ajouter avec la fonctionnalité qui les rend utiles :

- tests golden et E2E dans `app.yml` (dès les premiers composants et scénarios de recette) ;
- `contract.yml` (dès l'intégration de `ytmusicapi`).
