# ADR 0001 — Monorepo : client Flutter et serveur Python

- Statut : accepté
- Date : 2026-12-07

## Contexte

Le client doit tourner sur le web, Windows, macOS, Linux, Android et iOS avec une seule base de
code. Les données YouTube Music viennent de `ytmusicapi`, une bibliothèque Python sans
équivalent maintenu en Dart. Les deux parties évoluent ensemble : un changement de contrat
d'API touche les deux côtés.

## Décision

- **Client** : Flutter (Dart 3), dans `app/`. Une seule base de code pour les six plateformes,
  rendu identique, accessibilité vérifiable par tests (`meetsGuideline`).
- **Serveur** : Python 3.12+ avec FastAPI, dans `server/`, géré avec `uv`. Il enveloppe
  `ytmusicapi` ; les URL de flux restent résolues sur l'appareil
  ([sources-donnees.md](../conventions/sources-donnees.md)).
- **Un seul dépôt**, sans code partagé : le contrat est l'API versionnée `/v1/…`, dont le schéma
  OpenAPI est commité (`server/openapi.json`) pour que tout changement soit visible en revue.
  *Remplacé par l'[ADR 0007](0007-contrat-openapi-ecrit-d-abord.md) : contrat écrit d'abord,
  `docs/api/openapi.json`.*
- **Gitflow** et une version SemVer commune aux deux projets ([git.md](../conventions/git.md)).

## Conséquences

- Une PR peut modifier le contrat et ses deux côtés à la fois.
- Deux chaînes d'outils (Flutter, uv) sur le poste de développement et en CI ; chaque workflow ne
  tourne que si son dossier change (ADR 0002).
- Un bug de `ytmusicapi` se corrige par une mise à jour du serveur, sans republier l'app.
