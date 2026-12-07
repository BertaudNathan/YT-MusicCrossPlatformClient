# 5. Choix techniques et justifications

Chaque choix est justifié par un besoin de [01](01-contexte-et-besoins.md) ou une contrainte de
[06](06-contraintes.md). Une décision structurante nouvelle ou remise en cause fait l'objet d'un
ADR dans [docs/adr/](../adr/).

## 5.1 Architecture d'ensemble

```text
┌──────────── Appareil ────────────┐          ┌──── Serveur (UE) ────┐
│ app/ Flutter                     │  HTTPS   │ server/ FastAPI      │
│  ├─ base locale chiffrée (drift) │◄────────►│  ├─ ytmusicapi        │──► YouTube Music
│  ├─ outbox (écritures différées) │ WebSocket│  ├─ sync temps réel   │
│  ├─ statistiques (calcul local)  │          │  └─ coffre chiffré    │
│  └─ youtube_explode_dart ────────┼──────────┼───────────────────────┼──► flux googlevideo
└──────────────────────────────────┘          └───────────────────────┘
```

| Décision | Justification | Alternatives écartées |
|---|---|---|
| **Monorepo** `app/` + `server/`, contrat = API `/v1` + schéma OpenAPI commité | un changement de contrat et ses deux côtés dans la même PR ; revue visible du contrat (BNF-11) | deux dépôts : synchronisation des versions et des PR plus lourde |
| **DDD**, features verticales, `Result` au lieu d'exceptions | domaine testable à 100 % sans framework ; source de données remplaçable (BNF-11, R1) | architecture en couches techniques : features couplées, tests plus lents |
| **Offline-first** : l'UI lit la base locale, le réseau la synchronise | O3 et BNF-05 ; interface instantanée, même avec un réseau lent | cache HTTP seul : pas d'écritures hors-ligne, états incohérents |
| **Flux audio résolus sur l'appareil** | les URL googlevideo sont liées à l'adresse IP qui les demande ; le serveur ne relaie pas d'audio (coût, CGU) ; cas du web : risque R2, question Q1 | résolution serveur : URL inutilisables par le client ; relais audio : bande passante et exposition juridique |
| **Statistiques calculées sur l'appareil** | O6 : aucune donnée d'écoute identifiable hors de l'appareil | statistiques serveur : le serveur saurait à qui elles appartiennent |

## 5.2 Client

| Besoin | Choix | Justification | Alternatives écartées |
|---|---|---|---|
| Framework multiplateforme | **Flutter** (Dart 3) | une base de code et un rendu identique sur les 6 plateformes (O1) ; sémantique d'accessibilité testable (`meetsGuideline`) ; sealed classes et pattern matching pour le DDD | React Native : desktop et web moins mûrs ; Kotlin Multiplatform : UI à écrire par plateforme ; applications natives : 6 bases de code |
| État et injection | **Riverpod** (+ générateur) | dépendances surchargeables en test, sans `BuildContext` ; flux réactifs adaptés à une base locale qui émet des `Stream` | Bloc : plus verbeux ; Provider : dépend du contexte de widget |
| Navigation | **go_router** | garde centrale (`redirect`) pour la connexion obligatoire ; liens profonds et URL web | Navigator 2.0 brut : beaucoup de code ; auto_route : génération de code supplémentaire |
| Modèles immuables | **freezed** + json_serializable | égalité, copie et unions générées ; moins de code à la main, donc moins de bugs | écriture manuelle : répétitive et source d'erreurs |
| Base locale | **drift** (SQLite ; WASM sur le web ; SQLCipher sur natif) | requêtes typées et réactives ; migrations testables ; seule option mûre qui couvre le web et le chiffrement | Isar, Hive : maintenance incertaine ; sqflite : pas de web, pas de flux réactifs |
| Audio | **just_audio** + **audio_service** | lecture en arrière-plan, contrôles de l'écran verrouillé et des touches média sur toutes les plateformes (US-PLAYER-02) | audioplayers : pas d'intégration aux contrôles système |
| Résolution des flux | **youtube_explode_dart** | bibliothèque Dart maintenue qui suit les changements de YouTube ; tourne sur l'appareil | yt-dlp : Python, inutilisable sur mobile |
| Clips vidéo | **media_kit** | lecture vidéo performante sur desktop et mobile, image dans l'image | video_player : desktop limité |
| HTTP | **dio** | intercepteurs pour l'authentification, les nouveaux essais et l'expurgation des journaux | `http` : pas d'intercepteurs |
| Téléchargements | **background_downloader** | reprise, arrière-plan, Wi-Fi uniquement (US-OFFLINE-02, 03) | téléchargement maison : fragile en arrière-plan |
| Chiffrement | **cryptography** (AES-256-GCM, HKDF) | chiffrement authentifié des téléchargements et du coffre ; détection de fichier altéré | chiffrement sans authentification (CBC) : altération non détectée |
| Secrets | **flutter_secure_storage** | Keychain / Keystore (MASVS) | shared_preferences : stockage en clair, interdit |
| Connectivité | **connectivity_plus** + sonde du serveur | l'état du réseau ne garantit pas l'accès à Internet | connectivity_plus seul : faux « en ligne » sur un Wi-Fi captif |
| Pochettes | **cached_network_image** | cache disque persistant, pochettes visibles hors-ligne | cache mémoire : perdu au redémarrage |
| Traductions | **gen-l10n** + ARB + intl | outil officiel ; une langue = un fichier ; pluriels ICU | easy_localization : chaînes non typées |
| Qualité | **very_good_analysis**, `check_metrics.dart`, lefthook | règles strictes appliquées automatiquement, en local et en CI ([ADR 0002](../adr/0002-ci-workflows-reutilisables.md)) | revue manuelle seule : non reproductible |

## 5.3 Serveur

| Besoin | Choix | Justification | Alternatives écartées |
|---|---|---|---|
| Accès à YouTube Music | **ytmusicapi** | bibliothèque la plus complète et la mieux maintenue : bibliothèque, playlists, likes, historique, paroles, recommandations | réimplémenter l'API interne en Dart : énorme et à maintenir seul ; API YouTube Data officielle : pas de bibliothèque musicale ni d'historique |
| Langage et framework | **Python 3.12+**, **FastAPI** | imposé par ytmusicapi ; validation Pydantic aux frontières ; schéma OpenAPI et WebSocket intégrés | Flask : pas de validation ni d'OpenAPI natifs ; Django : trop lourd pour une API sans état |
| Outils | **uv**, **ruff** (règles de sécurité Bandit), **mypy strict**, **pytest** | installation reproductible (`uv.lock`), lint et types stricts, symétriques de l'app | pip + requirements : pas de verrouillage complet |
| Authentification | **sans état** : jeton OAuth envoyé par le client à chaque requête | le serveur ne stocke aucun jeton ; une fuite du serveur n'expose aucun compte | session serveur : stockage de jetons à protéger |
| Synchronisation temps réel | **WebSocket** FastAPI, cloisonné par compte | US-SYNC-01 et 02 ; ytmusicapi ne fournit rien de tel | sondage HTTP : latence et charge |
| Coffre de statistiques | lots chiffrés côté client, indexés par un `VaultId` aléatoire | le serveur ne peut ni lire ni attribuer les statistiques (O6) | stockage en clair lié au compte : contraire à O6 |

## 5.4 Authentification

| Choix | Justification | Alternatives écartées |
|---|---|---|
| **OAuth 2.0 Google, flux « appareil »** (code saisi sur la page Google), client ID propre au projet | aucun mot de passe dans l'app ; Google interdit la connexion dans une WebView ; même parcours sur les 6 plateformes ; accessible (WCAG 3.3.8) | copie des cookies du navigateur : fragile, contraire aux CGU, risque de fuite ; WebView : bloquée par Google |
| **Espace local par compte**, identifiant = HMAC(sel de l'appareil, identifiant du compte) | données conservées à la déconnexion pour la rétrospective, mais cloisonnées et sans identité en clair | purge à la déconnexion : perte de l'historique ; base unique : fuite entre comptes |

## 5.5 Sources complémentaires

| Besoin | Choix | Justification |
|---|---|---|
| Paroles synchronisées | ytmusicapi (LyricFind) puis **LRCLIB** en repli | couverture maximale ; LRCLIB est ouvert et sans clé |
| Historique YouTube | `add_history_item` de ytmusicapi, pour les écoutes qualifiées | US-STATS-01 ; même seuil de 30 s que les plateformes de streaming |

## 5.6 Outillage du projet

| Besoin | Choix | Justification |
|---|---|---|
| Flux Git | **Gitflow**, Conventional Commits, SemVer commune | versions stables sur `main`, intégration continue sur `develop` ([git.md](../conventions/git.md)) |
| CI/CD | **GitHub Actions** : `repo.yml` → workflows réutilisables, check unique `ci-ok` | ne lance que le projet modifié sans bloquer les PR ([ADR 0002](../adr/0002-ci-workflows-reutilisables.md)) |
| Dépendances | Dependabot, osv-scanner, pip-audit, actions épinglées par SHA | OWASP A06 et A08 |
| Tests E2E | integration_test (web), patrol (mobile natif) | patrol pilote les dialogues système (autorisations, notifications) |
