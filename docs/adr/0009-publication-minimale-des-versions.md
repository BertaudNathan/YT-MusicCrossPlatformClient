# ADR 0009 — Publication minimale des versions

- Statut : accepté
- Date : 2026-12-10

## Contexte

[ci-cd.md](../conventions/ci-cd.md) prévoit un workflow `release.yml` avant la première
`release/X.Y.Z` : builds signés de l'app, image Docker du serveur, `CHANGELOG.md` et GitHub
Release. Pour la 0.2.0, aucune clé de signature (keystore Android, certificats Apple) n'existe
et aucun serveur n'est hébergé (cahier des charges, Q2) : une app distribuée ne pourrait se
connecter à rien, et un build ne doit viser qu'une adresse HTTPS (securite.md, A02).

## Décision

Une publication **minimale**, qui grandira avec le projet :

- **Changelog.** `CHANGELOG.md` est généré par [git-cliff](https://git-cliff.org) depuis les
  Conventional Commits (`cliff.toml`) dans la branche `release/X.Y.Z`, et relu en PR. Les
  commits `test`, `chore`, `style` et de merge n'y figurent pas.
- **`release.yml`**, sur un tag `vX.Y.Z` :
  1. vérifie que le tag est sur `main` et que `app/pubspec.yaml` et `server/pyproject.toml`
     portent la même version ;
  2. construit l'image du serveur, la scanne (Trivy, comme la CI) et la publie sur GHCR
     (`ghcr.io/<propriétaire>/ytmusic-server:X.Y.Z`) avec le seul `GITHUB_TOKEN` ;
  3. construit l'app (web, Android, Windows, Linux) **uniquement si** la variable de dépôt
     `API_BASE_URL` est définie, et seulement en `https://`. Builds obfusqués
     (`--obfuscate --split-debug-info`, sauf web). L'APK est signé avec la clé de debug ;
  4. crée la GitHub Release : notes de la version tirées de `cliff.toml`, référence de l'image,
     archives de l'app s'il y en a.
- Pas de macOS ni d'iOS : ils exigent une signature Apple.

## Conséquences

- La 0.2.0 publie le changelog et l'image du serveur, sans build de l'app.
- Après la première publication, rendre le paquet GHCR public si l'image doit être tirée sans
  authentification (réglage du paquet sur GitHub).
- À faire quand les prérequis existeront : signature Android et Apple (secrets GitHub, A08),
  builds macOS et iOS, publication dans les stores, conservation privée des symboles de
  débogage (aujourd'hui jetés) pour lire les rapports de plantage.
