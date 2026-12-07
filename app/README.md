# ytmusic_client

Client Flutter (Web, Windows, macOS, Linux, Android, iOS). Règles du projet :
[CLAUDE.md](../CLAUDE.md) et [docs/conventions/](../docs/conventions/).

## Prérequis

- Flutter stable (Dart ≥ 3.14)

## Commandes (depuis `app/`)

```powershell
flutter pub get                    # dépendances + génération des traductions
flutter analyze --fatal-infos      # analyse statique (very_good_analysis)
dart format .                      # formatage
flutter test --coverage            # tests unitaires, widgets et accessibilité
flutter run -d windows             # ou chrome, android, ...
```

## État actuel

- Socle DDD : `Result` / `Failure`, langue de l'app (`AppLocale`, `ResolveLocale`).
- Design system : palette clair/sombre vérifiée en contraste (≥ 4.5:1), tailles,
  thème, `AppButton` (cible ≥ 48 dp).
- i18n : anglais et français, langue détectée depuis le système.
- Écran d'accueil public (le flux de connexion reste à brancher).
