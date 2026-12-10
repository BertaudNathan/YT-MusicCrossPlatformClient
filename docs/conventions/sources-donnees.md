# Sources de données et serveur

YouTube Music n'a **pas d'API publique officielle**. Choix retenu (ADR 0001) :

```text
app/ (Flutter) ──HTTPS──► server/ (FastAPI)
   │                    ├─ ytmusicapi : catalogue, bibliothèque, playlists, likes,
   │                    │               paroles (LyricFind), recommandations, historique
   │                    └─ WebSocket  : synchronisation temps réel entre appareils
   ├─ youtube_explode_dart : URL de flux audio/vidéo, résolues sur l'appareil
   │                         (les URL googlevideo sont liées à l'IP qui les demande)
   └─ LRCLIB : repli pour les paroles synchronisées
```

- La source est isolée derrière des interfaces de repository : changer d'implémentation
  ne touche jamais au domaine.
- Le serveur est **sans état pour l'authentification** : le client envoie son jeton OAuth
  (flux « appareil TV » Google, client ID propre au projet) à chaque requête ; le serveur ne
  stocke aucun jeton. Seul l'état de synchronisation entre appareils est conservé.
- Le décodage des flux casse régulièrement (changements YouTube) : il est couvert par des
  tests de contrat exécutés quotidiennement en CI, et toute erreur de lecture renvoie une
  `Failure` explicite, jamais un crash.
- Cadre pédagogique, API non officielle : respecter les CGU dans la mesure du possible.
  Pas d'export de fichiers audio : le hors-ligne est un **cache chiffré lisible uniquement par
  l'app** ([offline.md](offline.md)).
- Le serveur suit les mêmes règles que l'app : TDD (`pytest`), fonctions ≤ 30 lignes,
  `ruff` + `mypy --strict`, OWASP API Security Top 10, CI dédiée.
