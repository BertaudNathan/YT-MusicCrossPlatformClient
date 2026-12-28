# CLAUDE.md — YT-MusicCrossPlatformClient

Client YouTube Music multiplateforme (Web, Windows/macOS/Linux, Android, iOS) dont l'expérience
se rapproche de Spotify : bibliothèque, playlists, file d'attente, lecture en arrière-plan,
recherche, recommandations, mode hors-ligne, paroles synchronisées, statistiques et
rétrospective annuelle.

Langue : le code (identifiants, commits) est en **anglais** ; la documentation, le cahier de
recette et les échanges sont en **français**.

---

## 1. Règles non négociables

1. **TDD strict** : aucun code de production sans test qui échoue d'abord (Red → Green → Refactor).
   Un commit qui ajoute du comportement contient le test correspondant.
2. **Fonctions ≤ 30 lignes** (corps compris, hors signature et lignes vides). Méthodes `build()`
   incluses : au-delà, extraire un widget. Fichiers ≤ 300 lignes, classes ≤ 200 lignes,
   ≤ 4 paramètres positionnels (sinon paramètres nommés ou objet).
3. **DDD** : le domaine ne dépend de rien (ni Flutter, ni HTTP, ni package de persistance).
4. **Accessibilité** : contraste texte ≥ 4.5:1 (≥ 3:1 pour gros texte et composants UI), cibles
   tactiles ≥ 48×48 dp, chaque élément interactif a un label sémantique. Vérifié par tests.
5. **Sécurité** : aucun secret dans le dépôt, aucune donnée personnelle dans les logs, toute
   entrée externe validée à la frontière (value objects). Référentiels : OWASP Top 10 (web),
   OWASP MASVS / MASTG (mobile).
6. **Réutilisation** : avant de créer un widget, chercher s'il existe dans `app/lib/core/ui/`.
   Tout élément visuel utilisé deux fois devient un composant partagé.
7. **Rien n'est « fini »** tant que `dart format`, `flutter analyze` (0 warning) et
   `flutter test` ne passent pas localement.
8. **Offline-first** : l'interface lit toujours la base locale ; le réseau ne fait que la
   synchroniser. Aucune fonctionnalité ne plante ni ne bloque sans réseau.
9. **Connexion obligatoire** : aucun écran de contenu n'est accessible sans session
   YouTube Music valide. Pas de mode invité.
10. **Vie privée** : seul l'utilisateur peut relier ses données d'écoute à sa personne
    (RGPD, données conservées sur l'appareil, synchronisation uniquement chiffrée de bout en bout).

---

## 2. Conventions détaillées — à lire avant de travailler sur le thème

Avant toute tâche, **lire le ou les fichiers concernés** dans `docs/conventions/`. Ils font
partie des directives au même titre que ce fichier.

| Fichier | À lire quand la tâche touche… |
|---|---|
| [sources-donnees.md](docs/conventions/sources-donnees.md) | le serveur, `ytmusicapi`, la résolution des flux, les paroles |
| [offline.md](docs/conventions/offline.md) | la base locale, la synchronisation, l'outbox, les téléchargements, la connectivité |
| [auth.md](docs/conventions/auth.md) | la connexion, la session, le routeur, les espaces locaux par compte, la déconnexion |
| [stats.md](docs/conventions/stats.md) | l'historique d'écoute, les statistiques, la rétrospective, le coffre chiffré |
| [rgpd.md](docs/conventions/rgpd.md) | toute donnée personnelle (collecte, stockage, envoi, conservation, export) |
| [securite.md](docs/conventions/securite.md) | l'auth, le réseau, le stockage, le serveur, la configuration de build |
| [accessibilite.md](docs/conventions/accessibilite.md) | toute page ou tout widget visible |
| [composants.md](docs/conventions/composants.md) | le design system, un nouveau widget, la mise en page responsive |
| [i18n.md](docs/conventions/i18n.md) | tout texte visible, dates, nombres, langue |
| [tests.md](docs/conventions/tests.md) | l'écriture de tests, le cahier de recette |
| [ci-cd.md](docs/conventions/ci-cd.md) | les workflows GitHub Actions, les builds, les releases |
| [git.md](docs/conventions/git.md) | les branches, les commits, les PR, les versions (Gitflow) |

Toute modification d'une règle se fait dans le fichier thématique ; ce fichier-ci ne garde
que les règles transverses. Un nouveau thème = un nouveau fichier + une ligne dans ce tableau.

---

## 3. Stack technique

| Besoin | Choix |
|---|---|
| Langage / framework | Dart 3 (null-safety, sealed classes, records, patterns) / Flutter stable |
| État & injection | `flutter_riverpod` (+ `riverpod_generator`) |
| Navigation | `go_router` (routes typées) |
| Modèles immuables | `freezed` + `json_serializable` |
| Audio | `just_audio` + `audio_service` (arrière-plan, contrôles OS, écran verrouillé) |
| HTTP | `dio` avec intercepteurs (auth, retry, logs expurgés) |
| Persistance locale | `drift` (SQLite natif ; WASM + OPFS/IndexedDB sur le web), chiffrée via SQLCipher sur natif |
| Flux audio/vidéo | `yt-dlp` + Deno sur le serveur, qui relaie l'audio (`/v1/streams`, ADR 0011) |
| Vidéo (clips) | `media_kit` |
| Téléchargements | `background_downloader` (reprise, arrière-plan, Wi-Fi uniquement en option) |
| Chiffrement fichiers | `cryptography` (AES-256-GCM) |
| Connectivité | `connectivity_plus` + sonde de joignabilité réelle du serveur |
| Images en cache | `cached_network_image` (cache disque persistant pour les pochettes) |
| Secrets / tokens | `flutter_secure_storage` (Keychain / Keystore) — jamais `shared_preferences` |
| Serveur | Python 3.12+, FastAPI, `ytmusicapi`, WebSocket, `pytest` ([sources-donnees.md](docs/conventions/sources-donnees.md)) |
| i18n | `flutter_localizations` + `intl` + fichiers ARB (`gen-l10n`) ([i18n.md](docs/conventions/i18n.md)) |
| Lint | `very_good_analysis` + règles strictes dans `analysis_options.yaml` |
| Tests | `flutter_test`, `mocktail`, `integration_test`, `patrol` (E2E natif mobile), golden tests |

Toute nouvelle dépendance : justifier le besoin, vérifier maintenance (pub points, dernière
release), licence compatible et absence de vulnérabilité connue (`osv-scanner`).

---

## 4. Architecture (monorepo, DDD, feature-first)

Le dépôt contient deux projets indépendants et la documentation commune :

```text
app/                        # client Flutter (projet Dart autonome : pubspec.yaml ici)
  lib/
    core/                   # transverse, sans logique métier
      domain/               # Result<T,F>, Failure, ValueObject de base, Clock
      ui/                   # design system : tokens, thème, composants réutilisables
        tokens/             # couleurs, espacements, rayons, typographie, durées
        components/         # AppButton, AppIconButton, TrackTile, Artwork, ...
      infrastructure/       # client HTTP, stockage sécurisé, logger expurgé
      routing/
    features/
      <feature>/            # player, library, search, playlist, auth, queue, lyrics, stats...
        domain/             # entités, value objects, agrégats, interfaces de repository,
                            # événements de domaine — Dart pur
        application/        # cas d'usage (1 classe = 1 action, méthode `call`)
        infrastructure/     # DTO, mappers DTO↔domaine, implémentations de repository
        presentation/       # pages, widgets, controllers/notifiers Riverpod
    l10n/                   # fichiers ARB
    main.dart
  test/                     # miroir exact de lib/
  integration_test/         # E2E, un fichier par scénario du cahier de recette
  tool/                     # scripts (check_metrics.dart, ...)
server/                     # serveur Python (projet autonome : pyproject.toml ici, géré avec uv)
  src/ytmusic_server/
    domain/                 # entités, value objects, interfaces — Python pur
    application/            # cas d'usage
    infrastructure/         # ytmusicapi, stockage du coffre, WebSocket
    api/                    # routes FastAPI, schémas Pydantic
  tests/                    # miroir de src/
docs/                       # commun aux deux projets
  conventions/              # directives détaillées par thème (voir §2)
  adr/                      # Architecture Decision Records
  recette/                  # cahier de recette
  rgpd/                     # registre des traitements, cartographie des données
.github/workflows/          # un workflow par projet (voir ci-cd.md)
```

- `app/` et `server/` ne partagent **aucun code** ; leur seul contrat est l'API HTTP/WebSocket,
  versionnée (`/v1/…`) et décrite par le contrat OpenAPI 3.1 écrit d'abord,
  `docs/api/openapi.json` (ADR 0007), que des tests de conformité imposent au serveur.
- Une modification de contrat d'API met à jour les deux côtés dans la même PR, ou garde la
  compatibilité avec la version précédente.
- Les chemins Dart cités dans `docs/conventions/` sans préfixe sont relatifs à `app/lib/`
  (ex. `features/stats/` = `app/lib/features/stats/`).

**Règles de dépendance** (vérifiées en revue et par test d'architecture, dans les deux projets) :
`presentation → application → domain ← infrastructure`. Le domaine n'importe jamais
`package:flutter`, `dio`, `drift`, ni une autre feature (passer par `core` ou un événement).

**Conventions DDD**

- Value objects auto-validés via factory renvoyant `Result` (`TrackId.create(raw)`), constructeur
  privé : un objet invalide ne peut pas exister.
- Entités identifiées par un value object, jamais par `String` brut.
- Pas d'exceptions pour le flux métier : `sealed class Result<T, F extends Failure>`. Les
  exceptions techniques sont capturées dans l'infrastructure et converties en `Failure`.
- Langage ubiquitaire : Track, Album, Artist, Playlist, Queue, Library, PlaybackSession,
  Download, PendingChange, SyncState, ListeningEvent, QualifiedPlay, YearlyStats,
  AccountSpace, Retrospective. Un nouveau terme métier est ajouté au glossaire
  `docs/glossaire.md`.

---

## 5. Conventions de travail

- **Git : Gitflow** ([git.md](docs/conventions/git.md)). Toute branche de travail part de
  `develop` (`feature/<zone>-<description>`, `bugfix/…`) et y revient par PR ; `main` ne reçoit
  que `release/X.Y.Z` et `hotfix/X.Y.Z`. Jamais de commit direct sur `main` ni `develop`.
  Conventional Commits avec la zone en scope (`feat(app): add shuffle mode`). Petits commits
  atomiques test + code.
- **ADR** : toute décision structurante (choix de lib, source de données, schéma de cache)
  donne un fichier `docs/adr/NNNN-titre.md` (contexte, décision, conséquences).
- **Hooks pré-commit** (`lefthook.yml`) : format + analyze + métriques + tests du projet modifié,
  et format Conventional Commits du message. Installer une fois : `npx lefthook install`.
- Code généré (`build_runner`) non modifié à la main ; régénérer avec
  `dart run build_runner build --delete-conflicting-outputs`.
- Pas de `// ignore:` sans commentaire justificatif. Pas de `dynamic`, pas de `!` sur un nullable
  sans garantie démontrée.
- Commentaires : expliquer le *pourquoi*, pas le *quoi*. Doc `///` sur toute API publique de `core`.
- Avant chaque PR touchant auth, réseau ou stockage : lancer `/security-review`.

## 6. Commandes utiles

Application (depuis `app/`) :

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format .
flutter analyze
dart run tool/check_metrics.dart
flutter test --coverage
flutter test integration_test -d chrome
flutter run -d windows
```

Serveur (depuis `server/`) :

```powershell
uv sync
uv run ruff check .
uv run mypy --strict src tests
uv run pytest
uv run pytest tests/contract
uv run uvicorn ytmusic_server.api.main:app --reload --no-server-header --no-access-log --log-config logging.json --env-file .env
```

## 7. Checklist avant de déclarer une tâche terminée

- [ ] Fichiers de `docs/conventions/` concernés relus et respectés
- [ ] Tests écrits avant le code, tous verts
- [ ] Aucune fonction > 30 lignes, aucun fichier > 300 lignes
- [ ] `dart format` + `flutter analyze` propres
- [ ] Tests d'accessibilité présents pour toute nouvelle page/composant
- [ ] Aucune valeur visuelle en dur hors tokens
- [ ] Aucune chaîne visible en dur ; clés ajoutées dans tous les ARB avec `@description`
- [ ] Aucun secret ni donnée personnelle ajoutés ; logs expurgés
- [ ] Toute nouvelle route est protégée par la garde d'authentification (test de redirection)
- [ ] Comportement hors-ligne défini et testé (lecture locale, écriture via outbox, message clair)
- [ ] Donnée personnelle ajoutée/déplacée → `docs/rgpd/` à jour, durée de conservation définie,
      incluse dans l'export et la suppression
- [ ] Scénario du cahier de recette créé/mis à jour si comportement utilisateur modifié
- [ ] ADR rédigé si décision structurante
