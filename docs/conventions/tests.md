# TDD et stratégie de tests

Cycle pour toute tâche : écrire le test → l'exécuter et constater l'échec → code minimal →
vert → refactor → relancer. Ne jamais modifier un test pour le faire passer sans le signaler.

| Niveau | Cible | Outil | Seuil |
|---|---|---|---|
| Unitaire domaine | value objects, entités, agrégats | `test` | 100 % lignes |
| Unitaire application | cas d'usage (repositories mockés) | `mocktail` | 100 % |
| Infrastructure | mappers, repositories (HTTP simulé) | `mocktail`, fixtures JSON | ≥ 90 % |
| Widget | composants et pages | `flutter_test` | ≥ 80 % |
| Golden | composants du design system (clair/sombre, échelle texte 1.0/2.0) | `matchesGoldenFile` | — |
| Accessibilité | chaque page | guidelines Flutter (voir [accessibilite.md](accessibilite.md)) | 100 % pages |
| E2E | scénarios du cahier de recette | `integration_test` / `patrol` | 100 % scénarios critiques |
| Hors-ligne | repositories et cas d'usage en ligne / hors-ligne / réseau qui tombe en cours | `ConnectivityStatus` simulé, base `drift` en mémoire | chaque repository |
| Synchronisation | rejeu de l'outbox : ordre, idempotence, conflits, erreurs temporaires/définitives | `test` + horloge simulée | 100 % |
| Statistiques | `QualifiedPlay`, minutes, tops (égalités, multi-artistes, changement d'année et de fuseau, année bissextile) | `test` + horloge simulée | 100 % |
| Chiffrement coffre | aller-retour chiffrement, nonce unique, rejet si tag GCM altéré, aucune donnée de compte dans les requêtes | `test` | 100 % |
| Contrat | flux YouTube (résolution d'URL) et endpoints `ytmusicapi` réels | CI planifiée quotidienne | alerte si échec |
| Serveur | domaine, cas d'usage, API | `pytest`, `httpx2` (TestClient) | ≥ 90 % |

- Nommage : `test('should <résultat> when <condition>')`, structure Arrange / Act / Assert.
- Un test = un comportement. Pas de logique (if/boucle) dans les tests.
- Fixtures réseau dans `app/test/fixtures/` (et `server/tests/fixtures/`), anonymisées.
- Couverture globale minimale en CI : **90 %** (fichiers générés `*.g.dart`, `*.freezed.dart` exclus).
- Taille du code : `dart run tool/check_metrics.dart` (depuis `app/`). La limite de 30 lignes
  par fonction ne s'applique pas aux fichiers de `test/` (voir ADR 0002). La limite de
  4 paramètres positionnels ne s'applique pas à une méthode `@override`, dont la signature
  est imposée par la classe parente (ex. `PageTransitionsBuilder.buildTransitions`).
- Contrat serveur : `docs/api/openapi.json` est écrit d'abord ([ADR 0007](../adr/0007-contrat-openapi-ecrit-d-abord.md)).
  `server/tests/contract/` vérifie qu'il est un OpenAPI 3.1 valide et bien rédigé, que le
  serveur sert exactement ses routes, et provoque chaque réponse documentée pour la valider
  (statut, en-têtes, type de contenu, corps). Voir [docs/api/README.md](../api/README.md).

## Cahier de recette (`docs/recette/`)

Chaque scénario suit ce format et porte un identifiant référencé dans le test E2E :

```text
## REC-PLAYER-001 — Lancer la lecture d'un titre depuis la recherche
Priorité : critique | Plateformes : toutes | Test auto : app/integration_test/player/rec_player_001_test.dart
Préconditions : utilisateur connecté, réseau disponible
Étapes : 1. ... 2. ...
Résultat attendu : ...
Critères d'accessibilité : focus clavier, annonce lecteur d'écran "Lecture de <titre>"
Statut : ☐ OK ☐ KO — Version / date / testeur
```

Les scénarios obligatoires de chaque thème sont listés en fin de fichier de convention
correspondant ([offline.md](offline.md), [auth.md](auth.md), [stats.md](stats.md),
[rgpd.md](rgpd.md), [i18n.md](i18n.md)).

Les résultats par plateforme se notent dans le fichier de campagne de la version
(ex. [campagne-1.0.md](../recette/campagne-1.0.md)). Un nouveau scénario y ajoute sa ligne.
