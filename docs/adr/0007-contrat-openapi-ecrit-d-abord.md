# ADR 0007 — Contrat OpenAPI 3.1 écrit d'abord, erreurs RFC 9457

- Statut : accepté
- Date : 2026-12-10

## Contexte

L'app et le serveur ne partagent aucun code : leur seul lien est l'API HTTP `/v1`
([CLAUDE.md](../../CLAUDE.md) §4). Jusqu'ici, ce contrat était le schéma généré par FastAPI
(`server/openapi.json`), commité et comparé au code par un test. Ce schéma décrit ce que le
code fait, pas ce qui est promis :

- les erreurs ne sont pas décrites : seule la validation (422) apparaît, et les corps
  `{"detail": "<code>"}` ne figurent nulle part ;
- rien n'est partagé : pas de réponses, de paramètres ni de schéma de sécurité réutilisables ;
- identifiants d'opération générés (`token_v1_auth_token_post`), aucun exemple, aucune
  contrainte sur les réponses ;
- toute modification du code réécrit le contrat, sans relecture de ce qu'il engage côté app.

## Options étudiées

| Option | Pour | Contre |
|---|---|---|
| **A. Contrat écrit d'abord** (`docs/api/openapi.json`) + tests de conformité du serveur | forme du contrat entièrement maîtrisée ; relu en revue comme un document ; l'app peut s'en servir avant le serveur | deux sources (contrat et code) : il faut un test qui les tient alignées |
| B. Génération FastAPI enrichie par post-traitement | une seule source | contrôle limité (réponses partagées, exemples, `$ref`) ; contrat dicté par le code |

Pour les erreurs :

| Option | Pour | Contre |
|---|---|---|
| **RFC 9457 `application/problem+json`** | format standard, décrit une fois ; code d'erreur stable lisible par machine | changement du corps des erreurs du serveur |
| Garder `{"detail": "<code>"}` | aucun changement | format maison, propre à FastAPI |

## Décision

**Option A, erreurs RFC 9457.**

- **Contrat** : `docs/api/openapi.json`, OpenAPI **3.1.1**, JSON, dialecte JSON Schema
  2020-12. C'est la source de vérité de l'API ; toute évolution du serveur commence par lui.
- **Réutilisation** : erreurs, réponses, corps de requête, en-têtes et schéma de sécurité sont
  des composants référencés (`$ref`) ; aucune réponse d'erreur n'est décrite en ligne.
- **Bonnes pratiques** : `operationId` stable en camelCase, résumé, description et tag pour
  chaque opération ; exemples valides ; contraintes explicites (longueurs, motifs, bornes) ;
  objets fermés (`additionalProperties: false`) ; sécurité `bearer` déclarée là où elle est
  exigée, avec l'en-tête `WWW-Authenticate` des 401 (RFC 6750).
- **Erreurs** : toutes les réponses 4xx et 5xx, y compris 404, 405 et 500, sont des
  `application/problem+json` : `type` (URI de la page qui décrit l'erreur,
  [erreurs.md](../api/erreurs.md)), `title`, `status`, `detail` facultatif, et l'extension
  `code` (identifiant stable, en snake_case, que l'app peut tester). La validation (422)
  ajoute `errors`, la liste des champs refusés, sans recopier les valeurs reçues.
- **Conformité** (tests `pytest` du serveur) : le contrat est un OpenAPI 3.1 valide ; les
  routes du serveur et celles du contrat sont les mêmes ; chaque réponse documentée est
  provoquée et son statut, son type de contenu et son corps sont validés contre le contrat ;
  les exemples respectent leurs schémas ; les règles de rédaction ci-dessus sont vérifiées.
- **Schéma généré retiré** : FastAPI ne publie plus `/openapi.json` ni `/docs` (un second
  contrat, divergent, serait trompeur) ; `server/openapi.json` et son export sont supprimés.

## Conséquences

- Une PR qui change l'API modifie d'abord `docs/api/openapi.json`, puis le serveur (et l'app
  si besoin) ; les tests de conformité échouent tant que les deux ne concordent pas.
- `info.version` suit la version du contrat (SemVer) : mineure pour un ajout compatible,
  majeure (et nouveau préfixe `/v2`) pour une rupture.
- L'app ne lit aujourd'hui que les codes HTTP : le changement du corps des erreurs ne la
  touche pas ; elle pourra lire `code` pour des messages plus précis.
- Les URI `type` pointent vers la documentation du dépôt sur GitHub : elles restent stables
  tant que le fichier `docs/api/erreurs.md` et ses ancres ne sont pas renommés.
- Le contrôle de style (règles de rédaction) est fait par un test Python plutôt que par un
  outil Node (Spectral, Redocly), pour ne pas ajouter de chaîne d'outils à la CI du serveur.
