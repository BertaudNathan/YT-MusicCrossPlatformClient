# ADR 0008 — Image Docker du serveur

- Statut : accepté
- Date : 2026-12-10

## Contexte

Le serveur doit être hébergé dans l'UE chez un hébergeur encore à choisir (cahier des charges,
question Q2), probablement sous forme de conteneur. [ci-cd.md](../conventions/ci-cd.md) prévoit
la construction et le scan d'une image dès le premier `Dockerfile`, et `release.yml` doit
publier une image taguée avec la version. L'image transporte le serveur mais jamais ses
secrets (client OAuth, ADR 0003), et doit respecter le journal d'accès de l'ADR 0005.

## Options étudiées

| Option | Pour | Contre |
|---|---|---|
| **A. `python:3.14-slim` multi-étapes, `uv sync --locked`** | même Python et mêmes versions verrouillées que la CI ; shell présent pour diagnostiquer ; image officielle suivie par Dependabot | quelques paquets Debian inutiles à surveiller (scan) |
| Image distroless | surface minimale | Python 3.14 non fourni ; diagnostic difficile ; version de Python différente de la CI |
| Alpine | petite | musl : roues binaires (uvloop, httptools) à recompiler ; comportement différent de la CI |

## Décision

Option A, `server/Dockerfile` :

- **Deux étapes.** La première crée `/opt/venv` avec `uv sync --locked --no-dev --no-editable`,
  à partir de `uv.lock`. Les dépendances sont installées avant les sources pour garder la
  couche en cache. La seconde ne copie que l'environnement et `logging.json`, sans uv ni
  sources ni outils de dev.
- **Épinglage.** Les images de base (Python, uv) sont épinglées par digest, que Dependabot
  (`docker`, `/server`) met à jour ; uv a la même version que la CI.
- **Utilisateur.** Le processus tourne sous un utilisateur système `app` (uid 10001), sans
  shell de connexion. pip, inutile à l'exécution, est retiré.
- **Lecture seule.** Le système de fichiers peut être monté en lecture seule : le seul dossier
  écrit est `/app/logs`, un volume (journal d'accès conservé 30 jours, ADR 0005). Le bytecode
  est compilé au build.
- **Secrets.** Aucun secret ni `.env` dans l'image : `.dockerignore` n'admet que
  `pyproject.toml`, `uv.lock`, `README.md`, `logging.json` et `src/`. `YTM_OAUTH_CLIENT_ID`
  et `YTM_OAUTH_CLIENT_SECRET` sont passés à l'exécution par l'hébergeur.
- **Exécution.** uvicorn écoute sur `0.0.0.0:8000`, avec les mêmes options qu'en local
  (`--no-server-header --no-access-log --log-config logging.json`). Le TLS est terminé par le
  proxy de l'hébergeur ; `FORWARDED_ALLOW_IPS` y désigne ce proxy pour que l'IP journalisée
  (tronquée) soit celle du client et non celle du proxy.
- **Santé.** Un `HEALTHCHECK` interroge `/v1/health` avec la bibliothèque standard.
- **CI.** `server.yml` (job `image`) construit l'image, la démarre durcie (`--read-only`,
  `--cap-drop ALL`, `no-new-privileges`) jusqu'à ce que `/v1/health` réponde, puis la scanne
  avec Trivy (image officielle épinglée par digest, sans action tierce) : toute vulnérabilité
  HIGH ou CRITICAL corrigeable fait échouer la CI.

## Conséquences

- Lancer en production avec `--read-only --cap-drop ALL --security-opt no-new-privileges`,
  un volume sur `/app/logs` et les secrets en variables d'environnement (voir
  `server/README.md`).
- Le `HEALTHCHECK` ajoute une ligne au journal d'accès toutes les 30 s (IP `127.0.0.0`, sans
  donnée personnelle).
- Le digest de Trivy dans `server.yml` n'est pas suivi par Dependabot : le mettre à jour à la
  main, avec les autres outils de CI.
- La publication de l'image (registre, tag de version) relève de `release.yml`.
