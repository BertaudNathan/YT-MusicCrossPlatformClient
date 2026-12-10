# ADR 0003 — Connexion OAuth Google par code, relayée par le serveur

- Statut : accepté (amendé le 2026-12-09 : révocation relayée par le serveur)
- Date : 2026-12-08

## Contexte

La connexion est obligatoire (CLAUDE.md, règle 9) et passe par le flux OAuth 2.0 Google
« appareil » ([RFC 8628](https://rfc-editor.org/rfc/rfc8628)) : l'app affiche un code, l'utilisateur le
saisit sur la page Google ouverte dans le navigateur système, l'app attend la validation
([auth.md](../conventions/auth.md), US-AUTH-01).

Contraintes constatées :

- Depuis novembre 2024, YouTube n'accepte plus le client OAuth partagé de `ytmusicapi` : chaque
  projet doit créer son propre client de type **« TV et appareils à saisie limitée »** dans la
  Google Cloud Console. Ce type de client exige un `client_secret` pour échanger le code et
  rafraîchir les jetons.
- Un secret intégré à un binaire distribué (APK, EXE, bundle web) est lisible par quiconque
  l'extrait ; la règle 5 interdit en outre tout secret dans le dépôt.
- Sur le web, le navigateur applique CORS : rien ne garantit que les points d'accès Google du
  flux appareil acceptent des appels depuis une page web (risque R2 du cahier des charges).
- Le serveur est sans état pour l'authentification : il ne stocke aucun jeton
  ([sources-donnees.md](../conventions/sources-donnees.md)).

## Options étudiées

| Option | Pour | Contre |
|---|---|---|
| **A. L'app parle directement à Google**, secret passé au build (`--dart-define`) | connexion possible même serveur en panne | secret extractible de chaque binaire ; web probablement bloqué par CORS ; secret à injecter dans 6 builds |
| **B. Le serveur relaie le flux** (code, attente, rafraîchissement) ; il seul détient le secret | aucun secret dans l'app ; même code sur les 6 plateformes, web compris ; secret remplaçable sans republier l'app (R4) | connexion et rafraîchissement dépendent du serveur — mais tout le contenu en dépend déjà |

## Décision

**Option B.** Le serveur expose trois routes publiques, sans état, qui relaient Google :

| Route | Rôle |
|---|---|
| `POST /v1/auth/device-code` | demande un code à Google ; renvoie `userCode`, `verificationUrl`, `expiresIn`, `interval` et le `deviceCode` opaque |
| `POST /v1/auth/token` | échange le `deviceCode` ; renvoie `pending`, `slow_down`, `denied`, `expired` ou les jetons |
| `POST /v1/auth/refresh` | échange un `refreshToken` contre un nouveau jeton d'accès |
| `POST /v1/auth/revoke` | révoque un jeton chez Google à la déconnexion ; 204, y compris pour un jeton déjà invalide |

- **Jetons** : stockés uniquement dans l'app (`flutter_secure_storage`). Le serveur les relaie
  sans les écrire nulle part ni les journaliser ; ensuite, l'app envoie le jeton d'accès à chaque
  requête (`Authorization: Bearer`) et le serveur le vérifie (audience = client du projet,
  périmètre YouTube) avant d'appeler `ytmusicapi`.
- **Périmètre minimal** : `https://www.googleapis.com/auth/youtube` seul (R4).
- **Identité du compte** : `AccountId` = identifiant de la chaîne YouTube du compte choisi,
  renvoyé par une route `GET /v1/me` avec son nom affiché. Il couvre les comptes de marque, que
  Google fait choisir sur l'écran de consentement. Un jeton n'est lié qu'à une chaîne et aucune
  API ne liste les autres : changer de chaîne (US-AUTH-04) passe par une déconnexion, qui
  révoque l'accès et garde les données locales, puis un nouveau code.
- **Secret** : variables d'environnement du serveur (`YTM_OAUTH_CLIENT_ID`,
  `YTM_OAUTH_CLIENT_SECRET`), fournies par l'hébergeur ou par GitHub Secrets ; un fichier
  `.env` local non versionné pour le développement, avec un `.env.example` sans valeur.
- **Déconnexion** : l'app supprime ses jetons, verrouille l'espace local, puis demande la
  révocation **par le serveur** (`POST /v1/auth/revoke`), au mieux et sans l'attendre :
  hors-ligne, la déconnexion reste immédiate et l'utilisateur peut retirer l'accès depuis son
  compte Google. Amendement du 2026-12-09 : la version initiale faisait appeler Google
  directement par l'app ; le point de révocation de Google ne répond pas aux appels
  JavaScript d'une autre origine (CORS), ce qui l'aurait rendu inutilisable sur le web, et
  passer par le serveur garde un seul chemin pour toutes les opérations OAuth. Le point de
  révocation n'exige pas le secret : le serveur ne l'envoie pas.

## Modélisation des menaces (STRIDE)

| Menace | Exemple | Parade |
|---|---|---|
| Usurpation | un tiers appelle le relais avec un `deviceCode` volé | le code n'est valable que quelques minutes et lié à la validation de l'utilisateur ; HTTPS uniquement ; limitation de débit par client |
| Altération | une page imite le code Google | l'app n'ouvre que l'URL de vérification Google en liste blanche, dans le navigateur système, jamais en WebView |
| Répudiation | — | journal serveur des appels au relais, sans jeton ni identifiant (rgpd.md) |
| Divulgation | jeton dans un journal, une URL ou un message d'erreur | jetons jamais en paramètre d'URL ni journalisés (logger expurgé des deux côtés) ; test qui le vérifie ; stockage sécurisé côté app |
| Déni de service | appels massifs au relais, quota Google épuisé | limitation de débit par client et global ; respect de `interval` et de `slow_down` |
| Élévation | jeton d'un autre client OAuth accepté par le serveur | vérification de l'audience et du périmètre de chaque jeton |

## Conséquences

- L'app ne contient aucun secret ; le parcours de connexion est identique sur les 6 plateformes.
- La première connexion et le rafraîchissement exigent que le serveur soit joignable ; hors-ligne,
  la session existante reste utilisable (auth.md).
- Le serveur doit être déployé (question Q2) avant de pouvoir se connecter ailleurs qu'en local.
- Le mainteneur crée une fois le client OAuth « TV et appareils à saisie limitée » et active
  l'API YouTube Data v3 dans la Google Cloud Console.
- Risque : YouTube peut de nouveau refuser les jetons OAuth pour `ytmusicapi` (R1, R4) ; les tests
  de contrat quotidiens doivent couvrir une requête authentifiée.
