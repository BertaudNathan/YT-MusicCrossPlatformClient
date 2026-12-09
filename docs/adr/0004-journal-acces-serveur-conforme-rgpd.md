# ADR 0004 — Journal d'accès du serveur conforme au RGPD

- Statut : accepté
- Date : 2026-12-09

## Contexte

[rgpd.md](../conventions/rgpd.md) et la politique de confidentialité affichée dans l'app
promettent des journaux techniques conservés **30 jours au plus**, avec une **adresse IP
tronquée** et **sans jeton ni identifiant de compte**. Le journal d'accès par défaut d'uvicorn
écrit l'IP complète et la ligne de requête avec sa query string, et n'écrit rien sur disque :
aucune durée de conservation n'est maîtrisée.

## Options étudiées

| Option | Pour | Contre |
|---|---|---|
| **A. Formateur sur `uvicorn.access`** | peu de code | dépend du format interne d'uvicorn ; la query string est déjà dans le message ; l'IP doit être réécrite par analyse de texte |
| **B. Middleware du projet + `--no-access-log`** | champs choisis un à un (rien d'autre ne peut fuir) ; route sous forme de gabarit ; testable avec `TestClient` | un middleware de plus |
| Conservation par `logrotate` / journald | outil standard | dépend de l'hébergeur (non désigné) ; invisible et non testé dans le dépôt |
| **Conservation par `TimedRotatingFileHandler`** | dans le dépôt, testée, identique partout | rotation déclenchée seulement à l'écriture (voir conséquences) |

## Décision

**Option B**, avec une conservation gérée par le serveur lui-même.

- `api/access_log.py` : middleware le plus externe, un enregistrement par requête sur le logger
  `ytmusic_server.access` : IP tronquée (IPv4 → /24, `203.0.113.0` ; IPv6 → /48 ; IPv4 mappée
  traitée en IPv4 ; illisible → `-`), méthode, gabarit de route (`/v1/items/{item_id}`, pas
  l'identifiant) ou chemin brut si aucune route ne correspond, code de réponse (500 si une
  exception remonte). Aucun en-tête, aucune query string, aucun identifiant de compte.
- `infrastructure/log_files.py` : `RetainedFileHandler`, fichier `logs/access.log` tourné chaque
  jour à minuit UTC, fichier courant + 29 sauvegardes = 30 jours ; il supprime aussi, à
  l'ouverture et à chaque rotation, toute sauvegarde dont la dernière écriture date de plus de
  30 jours. `UtcFormatter` préfixe un horodatage ISO 8601 UTC.
- `server/logging.json` : configuration passée à uvicorn (`--log-config logging.json`), avec
  `--no-access-log` ; `uvicorn.access` y est aussi rendu muet si le drapeau est oublié.

## Conséquences

- La promesse de la politique de confidentialité est tenue et vérifiée par des tests
  (`tests/api/test_access_log.py`, `tests/infrastructure/test_log_files.py`).
- La rotation et la purge ne s'exécutent qu'à l'écriture ou au démarrage : un serveur resté
  **sans aucune requête ni redémarrage** pendant plusieurs jours garde ses sauvegardes jusqu'à la
  prochaine requête. Au déploiement, un redémarrage quotidien ou une sonde de santé régulière
  (qui écrit une ligne) suffit à fermer cet écart.
- Derrière un proxy inverse, l'IP journalisée est celle du proxy tant qu'uvicorn n'est pas lancé
  avec `--proxy-headers --forwarded-allow-ips <proxy>` ; à régler avec le choix de l'hébergeur.
- Les journaux sont écrits dans `server/logs/` (relatif au dossier de lancement), ignoré par Git.
