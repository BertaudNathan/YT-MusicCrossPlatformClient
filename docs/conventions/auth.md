# Authentification obligatoire et espaces locaux

**Règle** : l'application n'est utilisable qu'avec un compte YouTube Music connecté. Seuls
les écrans de connexion, de mentions légales, de politique de confidentialité et de
déclaration d'accessibilité sont publics.

**Parcours**

- Premier lancement : écran de connexion → flux OAuth « appareil » Google (code affiché dans
  l'app, saisi sur la page Google ouverte dans le navigateur système ; bouton « Copier le
  code » et ouverture automatique de la page) → sélection du compte si plusieurs comptes ou
  comptes de marque, **sur la page Google** (le jeton est lié à une seule chaîne) →
  synchronisation initiale de la bibliothèque → accueil.
- L'accueil affiche la chaîne connectée. **« Changer de compte »** : confirmation, puis
  déconnexion qui garde les données (espace verrouillé, accès révoqué) et nouveau code, pour
  choisir un autre compte ou une autre chaîne sur la page Google.
- Le premier lancement **nécessite le réseau** : hors-ligne, l'écran de connexion l'explique
  et propose de réessayer.
- Lancements suivants : session restaurée depuis `flutter_secure_storage`, sans réseau requis.

**Garde de navigation**

- `go_router` `redirect` central : toute route hors liste publique redirige vers la connexion
  si `AuthState` n'est pas `Authenticated`. Pas de vérification dispersée dans les pages.
- La route demandée (deep link) est mémorisée et rouverte après connexion, après validation.
- `AuthState` est un `sealed class` du domaine : `Unknown` (démarrage, écran de chargement),
  `Unauthenticated`, `Authenticated(Account)`, `SessionExpired(Account)`.

**Session et hors-ligne**

- Hors-ligne, une session déjà ouverte reste valide : le contenu local est utilisable même
  si le jeton d'accès a expiré ; il sera rafraîchi au retour du réseau.
- Rafraîchissement refusé (jeton révoqué, mot de passe changé) → `SessionExpired` : écran
  de reconnexion. Reconnexion au **même compte** : tout est retrouvé et l'outbox est rejouée ;
  **autre compte** : l'espace du premier est verrouillé, celui du second s'ouvre.
- Le contenu téléchargé exige une validation en ligne de la session au moins tous les
  **30 jours** ; au-delà, lecture locale bloquée jusqu'à reconnexion (message explicite).
- Un seul compte actif à la fois. Changer de compte = verrouiller un espace, en ouvrir un autre.

**Espaces locaux par compte (données conservées à la déconnexion)**

- Chaque compte a son **espace local** sur l'appareil : base `drift` dédiée (historique
  d'écoute, statistiques, bibliothèque en cache, outbox) + dossier de téléchargements dédié,
  chiffrés avec une clé propre à l'espace (`SpaceKey`, 256 bits, en stockage sécurisé).
- Identifiant d'espace = `HMAC-SHA256(sel aléatoire de l'appareil, identifiant stable du
  compte Google)` : aucun identifiant de compte ni email n'est écrit en clair sur le disque
  (bases, dossiers, noms de fichiers). Le stockage sécurisé du système, chiffré, garde le
  compte connecté, le sel et les clés ([ADR 0006](../adr/0006-espaces-locaux-chiffres-par-compte.md)).
- Base d'espace : `drift` sur SQLite3MultipleCiphers, ouverte quand la session est
  `Authenticated`, fermée dès qu'elle ne l'est plus ; jamais ouverte si la bibliothèque
  chargée ne chiffre pas. Web : pas de base d'espace en 0.2.
- **Déconnexion** : révocation du jeton chez Google si en ligne, suppression des jetons,
  verrouillage de l'espace. Historique, statistiques, rétrospective et téléchargements sont
  **conservés** et retrouvés à la reconnexion du même compte. Les données d'un espace ne sont
  jamais accessibles depuis un autre compte (testé).
- L'écran de déconnexion propose une case **« Supprimer aussi mes données de cet appareil »**,
  décochée par défaut, avec la taille occupée (droit à l'effacement). Cochée : la base de
  l'espace est fermée, sa clé effacée (données illisibles même si un fichier résiste), puis
  son dossier supprimé. Pas de case sur le web en 0.2 (aucune donnée d'espace).
- Paramètres → « Autres sessions sur cet appareil » : liste des espaces verrouillés présents sur l'appareil, affichés
  **sans identité** (« Autre session — dernière utilisation : `<date>` — `<taille>` ») et
  supprimables pour libérer de la place.
- Espace non ouvert depuis plus longtemps que la durée de conservation choisie → supprimé
  automatiquement ([rgpd.md](rgpd.md)), à l'ouverture de l'espace d'un autre compte. Cette durée
  se lit dans le stockage sécurisé, sans ouvrir l'espace ; inconnue, la plus longue (5 ans)
  s'applique.
- Limite assumée et documentée : la protection entre comptes d'un même appareil est
  applicative ; une personne ayant le contrôle total de l'appareil déverrouillé pourrait en
  théorie extraire les clés du stockage sécurisé.

**Accessibilité de la connexion (RGAA / WCAG 2.2 — 3.3.8)** : pas de test cognitif ni de
saisie mémorisée exigée dans l'app ; le code est copiable, lisible par lecteur d'écran
caractère par caractère, avec un délai d'expiration affiché et un bouton pour en générer un
nouveau.

## Scénarios de recette obligatoires

- `REC-AUTH-001` premier lancement sans compte : aucun contenu accessible, y compris par deep link.
- `REC-AUTH-002` connexion complète par code appareil.
- `REC-AUTH-003` premier lancement hors-ligne : message + réessayer.
- `REC-AUTH-004` relance hors-ligne avec session existante.
- `REC-AUTH-005` jeton révoqué → reconnexion au même compte sans perte.
- `REC-AUTH-006` changement de compte : les données du premier compte (historique, téléchargements) sont invisibles depuis le second, puis retrouvées en revenant au premier.
- `REC-AUTH-007` session non validée depuis plus de 30 jours.
- `REC-AUTH-008` déconnexion avec « Supprimer aussi mes données » cochée → espace supprimé.
- `REC-AUTH-009` déconnexion : confirmation, jetons effacés, accès révoqué chez Google, y compris hors-ligne pour l'effacement.
- `REC-AUTH-010` changer de compte : chaîne affichée, nouveau code, choix du compte de marque sur la page Google, données de chaque chaîne retrouvées.
