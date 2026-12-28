# Sécurité (OWASP)

| Risque | Mesure |
|---|---|
| A01 Contrôle d'accès | Connexion obligatoire : garde centrale dans le routeur (`redirect`) sur toutes les routes non publiques, jamais seulement dans l'UI ; le serveur refuse toute requête sans jeton valide ; données locales cloisonnées par compte |
| A02 Crypto / stockage | Tokens en `flutter_secure_storage` ; HTTPS uniquement ; pas de cleartext (`network_security_config.xml` : `cleartextTrafficPermitted="false"` ; l'app publiée ne l'autorise que vers 127.0.0.1, l'appareil lui-même, pour lire les titres téléchargés (ADR 0028) ; le build debug y ajoute localhost et 10.0.2.2, pour le serveur de développement ; ATS iOS actif) ; base locale chiffrée (SQLCipher) et téléchargements chiffrés AES-256-GCM, exclus des sauvegardes cloud |
| A03 Injection | Requêtes `drift` paramétrées ; échappement des données affichées en WebView ; aucune construction d'URL par concaténation (utiliser `Uri`) |
| A04 Conception | Modélisation des menaces par feature dans l'ADR correspondant |
| A05 Configuration | CSP stricte sur le web (`app/web/index.html`), build release avec `--obfuscate --split-debug-info`, `debugPrint` désactivé en release |
| A06 Composants vulnérables | `osv-scanner` + Dependabot en CI, versions verrouillées (`app/pubspec.lock` et `server/uv.lock` commités) |
| A07 Authentification | OAuth 2.0 Google, flux « appareil » (code saisi sur la page Google dans le navigateur système, jamais en WebView), jetons uniquement côté client, déconnexion qui révoque et supprime les jetons et verrouille l'espace local chiffré du compte |
| A08 Intégrité | Signature des builds, secrets CI dans GitHub Secrets, actions GitHub épinglées par SHA |
| A09 Journalisation | Logger centralisé qui expurge tokens, emails, IDs utilisateur ; aucun `print` |
| A10 SSRF / redirections | Liste blanche des hôtes appelés ; deep links validés avant navigation |

Mobile (MASVS) : pas de données sensibles en capture d'écran du multitâche si connecté,
détection basique root/jailbreak non bloquante, permissions minimales dans les manifestes.
Serveur (OWASP API Security Top 10) : jeton client validé à chaque requête et jamais
persisté ni journalisé, limitation de débit par client, CORS restreint aux origines de l'app,
validation des entrées par modèles Pydantic, WebSocket authentifié et cloisonné par compte.
Outbox : les `PendingChange` sont validés comme toute entrée externe au moment du rejeu.
Avant chaque PR touchant auth, réseau ou stockage : lancer `/security-review`.
