# Sources de données et serveur

YouTube Music n'a **pas d'API publique officielle**. Choix retenu (ADR 0001) :

```text
app/ (Flutter) ──HTTPS──► server/ (FastAPI)
   │                    ├─ ytmusicapi : catalogue (recherche, pages et radios anonymes, ADR 0010),
   │                    │               album et artistes des titres du compte (ADR 0027),
   │                    │               paroles, recommandations
   │                    ├─ API YouTube Data v3 : compte, bibliothèque, likes, playlists,
   │                    │               avec le jeton de l'utilisateur (ADR 0018)
   │                    ├─ yt-dlp (+ Deno) : flux audio résolus et relayés par le serveur
   │                    │               (`/v1/streams`, ADR 0011) ; les URL googlevideo
   │                    │               sont liées à l'IP qui les demande
   │                    ├─ LRCLIB     : paroles que YouTube Music n'a pas, ou pas minutées (ADR 0039)
   │                    └─ WebSocket  : synchronisation temps réel entre appareils
```

- La source est isolée derrière des interfaces de repository : changer d'implémentation
  ne touche jamais au domaine.
- Le serveur est **sans état pour l'authentification** : le client envoie son jeton OAuth
  (flux « appareil TV » Google, client ID propre au projet) à chaque requête ; le serveur ne
  stocke aucun jeton. Seul l'état de synchronisation entre appareils est conservé, et, si la
  personne qui l'héberge l'active, l'audio des titres déjà lus
  ([ADR 0033](../adr/0033-cache-audio-d-un-serveur-prive.md)).
- YouTube Music refuse les jetons OAuth depuis août 2025 ([ADR 0010](../adr/0010-recherche-anonyme-et-jeton-verifie.md)) :
  le catalogue public est interrogé **sans compte**, après vérification du jeton de
  l'utilisateur auprès de Google (`tokeninfo` : émis pour notre client, portée `youtube`).
  Les fonctions du compte (identité, bibliothèque, likes, playlists) passent par l'**API
  YouTube Data v3** avec le jeton de l'utilisateur ([ADR 0018](../adr/0018-bibliotheque-par-l-api-youtube-data.md)) :
  quota de 10 000 unités par jour pour le projet, 1 par page lue et 50 par écriture.
  Les albums et artistes enregistrés n'y existent pas : ils restent dans l'espace local du
  compte.
- La résolution des flux casse régulièrement (changements YouTube) : yt-dlp est tenu à jour
  (Dependabot), et la résolution est couverte par des
  tests de contrat exécutés quotidiennement en CI, et toute erreur de lecture renvoie une
  `Failure` explicite, jamais un crash.
- Quand YouTube bloque le serveur (trop de demandes), ne jamais insister ni contourner : la
  résolution se met en pause et l'app s'arrête avec un message
  ([ADR 0041](../adr/0041-pause-quand-youtube-bloque.md)).
- Cadre pédagogique, API non officielle : respecter les CGU dans la mesure du possible.
  Pas d'export de fichiers audio : le hors-ligne est un **cache chiffré lisible uniquement par
  l'app** ([offline.md](offline.md)).
- Le serveur suit les mêmes règles que l'app : TDD (`pytest`), fonctions ≤ 30 lignes,
  `ruff` + `mypy --strict`, OWASP API Security Top 10, CI dédiée.
