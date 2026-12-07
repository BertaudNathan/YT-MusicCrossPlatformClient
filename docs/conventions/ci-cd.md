# CI/CD (GitHub Actions)

Pipeline sur chaque PR :
1. `dart format --set-exit-if-changed .`
2. `flutter analyze --fatal-infos`
3. Vérification taille des fonctions/fichiers (script `tool/check_metrics.dart`)
4. `flutter test --coverage` + seuil de couverture
5. Tests golden et accessibilité
6. `osv-scanner` (dépendances) + `gitleaks` (secrets)
7. Builds : web, Android (apk/aab), Windows, Linux, macOS + iOS sur runner macOS
8. E2E : web (Chrome headless) et Android (émulateur, y compris scénarios réseau coupé) sur
   `main` et les tags
9. Serveur : `ruff`, `mypy --strict`, `pytest --cov`, `pip-audit`, image Docker scannée

Workflow planifié (quotidien) : tests de contrat contre YouTube réel (résolution de flux,
endpoints `ytmusicapi` utilisés, écoute remontée dans l'historique d'un compte de test
dédié) ; un échec ouvre une issue automatiquement.

Release (tag `vX.Y.Z`) : builds signés, changelog généré depuis les commits, artefacts publiés
(GitHub Releases ; stores via fastlane plus tard). Branche `main` protégée, PR obligatoire.
