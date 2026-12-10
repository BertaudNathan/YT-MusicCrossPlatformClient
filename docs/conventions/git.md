# Git et Gitflow

## Branches permanentes

| Branche | Rôle | Reçoit |
|---|---|---|
| `main` | Code en production. Chaque commit est une version publiée, taguée `vX.Y.Z`. | uniquement `release/*` et `hotfix/*` |
| `develop` | Intégration de la prochaine version. Doit toujours compiler et passer la CI. | `feature/*`, `bugfix/*`, retours de `release/*` et `hotfix/*` |

Les deux sont **protégées** : pas de push direct, PR obligatoire, CI verte obligatoire,
historique linéaire non exigé (merges de release/hotfix conservés).

## Branches temporaires

| Type | Part de | Fusionne dans | Nom | Usage |
|---|---|---|---|---|
| Feature | `develop` | `develop` | `feature/<zone>-<description>` | nouvelle fonctionnalité, refactor, doc, CI |
| Bugfix | `develop` | `develop` | `bugfix/<zone>-<description>` | bug trouvé sur `develop`, pas encore en production |
| Release | `develop` | `main` **et** `develop` | `release/X.Y.Z` | stabilisation : numéro de version, changelog, corrections uniquement |
| Hotfix | `main` | `main` **et** `develop` (ou la `release/*` en cours) | `hotfix/X.Y.Z` | correctif urgent de la production |

- `<zone>` : `app`, `server`, `docs`, `ci` ou `repo` (transverse). Exemples :
  `feature/app-player-shuffle`, `feature/server-lyrics-endpoint`, `bugfix/app-queue-order`.
- `<description>` en anglais, `kebab-case`, courte.
- Une branche = un sujet. Une feature qui touche `app/` et `server/` (changement de contrat
  d'API) reste une seule branche et une seule PR.
- Aucune fonctionnalité nouvelle dans une `release/*` ou une `hotfix/*`.

## Commits

- **Conventional Commits** avec la zone en scope :
  `feat(app): add shuffle mode`, `fix(server): handle expired token`, `docs: add ADR 0002`,
  `ci(app): cache pub dependencies`, `test(app): cover offline replay`.
- Types : `feat`, `fix`, `refactor`, `test`, `docs`, `ci`, `build`, `chore`, `perf`, `style`.
  Changement cassant : `!` après le scope + pied `BREAKING CHANGE:`.
- Petits commits atomiques : le test et le code qu'il couvre dans le même commit.
- Jamais de secret, de donnée personnelle réelle ni de fichier généré non suivi.

## Pull requests et fusion

| PR | Cible | Stratégie de fusion |
|---|---|---|
| `feature/*`, `bugfix/*` | `develop` | **squash**, titre de PR au format Conventional Commit |
| `release/*`, `hotfix/*` | `main` | **merge commit** (`--no-ff`), puis tag `vX.Y.Z` sur `main` |
| retour `release/*`, `hotfix/*` | `develop` | **merge commit** (`--no-ff`) |

- Une PR décrit : quoi, pourquoi, comment tester, impact RGPD/sécurité/accessibilité s'il y en a.
- Une PR ne mélange pas refactor et changement de comportement.
- La branche temporaire est supprimée après fusion.

## Versions

- **SemVer** `MAJEUR.MINEUR.CORRECTIF`, une version commune à `app/` et `server/` (publiés
  ensemble). Le serveur expose sa version et la version d'API ; l'app vérifie la compatibilité
  au démarrage et affiche un message clair si une mise à jour est nécessaire.
- Le numéro de version est modifié **uniquement** dans une `release/*` ou une `hotfix/*`
  (`app/pubspec.yaml` et `server/pyproject.toml` ensemble).
- Le `CHANGELOG.md` à la racine est généré depuis les Conventional Commits au moment de la
  release, dans la branche `release/X.Y.Z` : `uvx git-cliff@2.14.2 --tag vX.Y.Z -o CHANGELOG.md`
  (`cliff.toml`, [ADR 0009](../adr/0009-publication-minimale-des-versions.md)). Le tag
  `vX.Y.Z` sur `main` déclenche `release.yml`.

## Commandes types

```powershell
# Démarrer une feature
git switch develop
git pull
git switch -c feature/app-player-shuffle

# Préparer une release
git switch develop
git pull
git switch -c release/0.2.0

# Après fusion de la release dans main (via PR)
git switch main
git pull
git tag -a v0.2.0 -m "v0.2.0"
git push origin v0.2.0
```
