# ADR 0002 — CI : un point d'entrée et des workflows réutilisables

- Statut : accepté
- Date : 2026-12-07

## Contexte

Le monorepo contient deux projets ; une PR qui ne touche que `server/` ne doit pas attendre les
builds Flutter. Or un workflow ignoré par un filtre `paths` reste « en attente » quand il est
marqué requis, ce qui bloque la fusion.

## Décision

- `repo.yml` est le seul workflow déclenché par les PR et les push. Il lance gitleaks et le lint
  Markdown, détecte les dossiers modifiés (`dorny/paths-filter`) et appelle `app.yml` et
  `server.yml` (`workflow_call`) seulement si besoin.
- Un job final `ci-ok` agrège les résultats ; c'est le **seul check requis** par la protection
  de `main` et `develop`. Un job ignoré compte comme réussi, un échec ou une annulation bloque.
- Les actions tierces sont épinglées par SHA de commit (avec la version en commentaire) ;
  Dependabot les met à jour, ainsi que les dépendances pub et uv, en visant `develop`.
- Les règles de taille du code (CLAUDE.md §1.2) sont vérifiées par `app/tool/check_metrics.dart`
  (AST de `package:analyzer`) côté app et par ruff (PLR, C90) côté serveur.
- Les mêmes vérifications tournent en local avant chaque commit via `lefthook`.

## Conséquences

- Ajouter un projet = un workflow réutilisable, un filtre et une entrée dans `needs` de `ci-ok`.
- Les builds complets (Windows, Linux, macOS, iOS) ne tournent qu'au push sur `develop`,
  `release/*` et `hotfix/*` ; une PR ne construit que le web et Android.
- `check_metrics` n'applique pas la limite de 30 lignes aux fichiers de `test/`, dont la fonction
  `main` grossit avec chaque `group` ; les autres limites s'y appliquent.
