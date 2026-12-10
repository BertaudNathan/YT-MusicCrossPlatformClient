# Contrat de l'API

- [openapi.json](openapi.json) : contrat OpenAPI 3.1 de l'API `/v1`, écrit d'abord et source de
  vérité ([ADR 0007](../adr/0007-contrat-openapi-ecrit-d-abord.md)).
- [erreurs.md](erreurs.md) : codes d'erreur (`application/problem+json`, RFC 9457).

## Faire évoluer l'API

1. Modifier `openapi.json` : opération (`operationId` en camelCase, résumé, description, tag),
   schémas fermés (`additionalProperties: false`), exemples, et réponses d'erreur par `$ref`
   vers `#/components/responses`. Un nouveau code d'erreur s'ajoute aussi à `ProblemCode` et
   à `erreurs.md`.
2. Changer `info.version` (SemVer) : mineure pour un ajout compatible ; une rupture passe par un
   nouveau préfixe (`/v2`).
3. Ajouter au serveur les scénarios de conformité (`server/tests/contract/`) : chaque réponse
   documentée doit être provoquée ; les tests échouent tant que le serveur ne suit pas.
4. Adapter le serveur, puis l'app si besoin, dans la même PR.

Vérifier depuis `server/` : `uv run pytest tests/contract`.
