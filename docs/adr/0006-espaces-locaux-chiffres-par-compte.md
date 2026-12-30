# ADR 0006 — Espaces locaux chiffrés par compte

- Statut : accepté
- Date : 2026-12-10

## Contexte

US-AUTH-07 : sur un appareil partagé, les données d'un compte (historique, statistiques,
bibliothèque en cache, outbox, téléchargements) doivent rester invisibles depuis un autre
compte, et être retrouvées à la reconnexion du même compte ([auth.md](../conventions/auth.md)).
Aucun identifiant de compte ne doit apparaître en clair dans un fichier ordinaire.

La pile prévoit `drift` chiffré « via SQLCipher ». Depuis drift 2.32 et `sqlite3` 3.x, le
paquet `sqlcipher_flutter_libs` est en fin de vie : le paquet `sqlite3` embarque lui-même
SQLite au moment du build (build hooks) et peut embarquer à la place
**SQLite3MultipleCiphers** (`sqlite3mc`), qui chiffre la base sur toutes les plateformes
natives.

## Options étudiées

| Option | Pour | Contre |
|---|---|---|
| `sqlcipher_flutter_libs` + `NativeDatabase` | SQLCipher, format éprouvé | paquet en fin de vie (`+eol`), incompatible avec la voie actuelle de `sqlite3` |
| **`sqlite3` 3.x avec `source: sqlite3mc`** + `NativeDatabase` | voie recommandée par drift, aucune bibliothèque native à fournir, Android / iOS / macOS / Windows / Linux | chiffrement non documenté sur le web avec drift |
| `encrypted_drift` | API dédiée | dépendance de plus, configuration ProGuard sur Android |
| Une seule base, cloisonnée par colonne `account` | simple | une fuite de requête expose tout ; une seule clé pour tous les comptes |

## Décision

- **Moteur** : `drift` 2.36 sur `sqlite3` 3.9, avec dans `app/pubspec.yaml` :
  `hooks: user_defines: sqlite3: source: sqlite3mc`. Chiffrement par défaut de
  SQLite3MultipleCiphers (ChaCha20-Poly1305). Pas de `drift_flutter`, qui dépend encore des
  paquets en fin de vie.
- **Une base par compte** : `<dossier support de l'app>/spaces/<SpaceId>/space.sqlite`.
- **`SpaceId`** = `HMAC-SHA256(sel de l'appareil, identifiant de la chaîne YouTube)`, en
  hexadécimal (64 caractères). Le sel (256 bits aléatoires, `Random.secure`) est créé au
  premier besoin et gardé dans le stockage sécurisé : sans lui, on ne peut pas relier un
  dossier à un compte, même en connaissant l'identifiant de chaîne.
- **`SpaceKey`** : 256 bits aléatoires par espace, gardés dans le stockage sécurisé sous
  `spaces.key.v1.<SpaceId>` et passés à `PRAGMA key` (encodés en base64url).
- **Fermeture sûre** : à l'ouverture, l'app vérifie `PRAGMA cipher` ; si le binaire chargé
  n'est pas SQLite3MultipleCiphers (repli silencieux sur le SQLite du système), la base
  n'est **pas** ouverte. Jamais de base en clair.
- **Cycle de vie** : l'espace du compte s'ouvre quand la session est `Authenticated` et se
  ferme (verrouillage) dès qu'elle ne l'est plus : déconnexion, expiration, autre compte. La
  clé n'est en mémoire que pendant que l'espace est ouvert. Un seul espace ouvert à la fois.
- **Ce qui reste dans le stockage sécurisé** (chiffré par le système : Keychain, Keystore,
  DPAPI…) : jetons, nom et identifiant de chaîne du compte connecté, sel, clés d'espaces.
  La règle « aucun identifiant de compte en clair sur le disque » vise les fichiers
  ordinaires : bases, dossiers, noms de fichiers.
- **Web** : pas de base persistante en 0.2. L'espace web est une base **en mémoire**, perdue à
  la fermeture de l'onglet, tant que le chiffrement avec `sqlite3mc.wasm` et le worker de
  drift n'est pas vérifié ; à revoir avant la 1.0 (hors-ligne web limité, [offline.md](../conventions/offline.md)).

## Modélisation des menaces (STRIDE)

| Menace | Exemple | Parade |
|---|---|---|
| Divulgation | un autre compte de l'appareil lit l'historique du premier | une base et une clé par compte ; seule la clé du compte connecté est chargée |
| Divulgation | copie du dossier de l'app (sauvegarde, appareil volé éteint) | bases chiffrées ; clés dans le stockage sécurisé du système |
| Divulgation | relier un dossier à une personne | `SpaceId` = HMAC avec un sel propre à l'appareil, aucun identifiant en clair |
| Altération | base modifiée hors de l'app | chiffrement authentifié (Poly1305) : base illisible, pas de données falsifiées |
| Divulgation | binaire SQLite sans chiffrement chargé par erreur | vérification de `PRAGMA cipher` avant toute écriture, sinon refus d'ouvrir |

Limite assumée : une personne contrôlant totalement l'appareil déverrouillé peut lire le
stockage sécurisé et donc les clés ([cahier des charges §6.1](../cahier-des-charges.md)).

## Conséquences

- Chaque feature qui persiste des données ajoute ses tables à la base de l'espace
  (`core/infrastructure/database/`) et la lit depuis l'espace ouvert : jamais de base
  partagée entre comptes.
- `build_runner` génère le code drift (`*.g.dart`, non modifié à la main).
- La case « Supprimer aussi mes données de cet appareil » (US-AUTH-05, REC-AUTH-008) et la
  liste des autres espaces (US-PRIVACY-07) s'appuient sur ces dossiers et ces clés.
- Les tests unitaires utilisent la même bibliothèque `sqlite3mc` que l'app (build hook) : le
  chiffrement est vérifié sur un vrai fichier.
- Effacer une clé rend sa base illisible : la suppression d'un espace efface d'abord la clé,
  puis le dossier. La base est fermée avant (fermeture idempotente : la déconnexion la
  ferme aussi). Un échec n'interrompt pas la déconnexion et n'est pas signalé en 0.2 : un
  dossier restant après l'oubli de la clé est illisible, et la liste des espaces
  (US-PRIVACY-07) permet de le supprimer.
- **Espaces des autres sessions** (US-PRIVACY-07) : jamais ouverts pour être listés ou purgés,
  leurs clés ne sont pas lues. La dernière utilisation est la date de modification de
  `space.sqlite`, où chaque ouverture écrit. La durée de conservation est recopiée dans le stockage
  sécurisé sous `spaces.kept_years.v1.<SpaceId>` ; elle passe à 0 quand la clé est effacée et
  disparaît avec les fichiers, pour qu'une suppression incomplète soit reprise à la purge suivante. L'espace du compte
  connecté est revérifié juste avant chaque suppression ; s'il n'est pas reconnu, rien n'est
  listé ni supprimé.
