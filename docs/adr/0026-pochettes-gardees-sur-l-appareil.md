# ADR 0026 — Pochettes gardées sur l'appareil

- Statut : accepté
- Date : 2026-12-26

## Contexte

[offline.md](../conventions/offline.md) demande un cache disque persistant pour les
pochettes, et la stack prévoit `cached_network_image`. Jusqu'ici, `ArtworkImage` utilisait
`Image.network`, qui ne garde les images qu'en mémoire : en mode avion, la bibliothèque, les
playlists et les pages album et artiste gardées s'affichaient sans aucune image.

Le seul cache disque existant, celui d'`audio_service` pour la notification (ADR 0012), est
vidé chaque fois que les contrôles du système sont retirés, y compris quand la session de
lecture est recréée au lancement de l'app : il ne peut pas servir.

## Décision

- `cached_network_image` (4.1, Baseflow, licence MIT, 150/160 points pub) et
  `flutter_cache_manager` (3.6), déjà présent par `audio_service`.
- Un cache propre aux pochettes (`DiskArtworkCache`, clé `artwork`), dans le dossier de cache
  de l'app, exclu des sauvegardes : 600 images au plus (environ 100 Mo), les moins
  récemment vues partent d'abord ; une image non revue depuis 60 jours est oubliée. Une
  image est servie depuis le disque, puis rafraîchie quand le serveur d'images la dit
  périmée ; sans réseau, la copie gardée reste affichée, même périmée.
- `ArtworkImage` tire ses images des `ArtworkImages` posées à la racine de l'app : le disque
  sur mobile et desktop, le réseau sur le web (le navigateur a son cache) et en test. Les
  images restent redimensionnées au décodage, comme avant.
- Le cache n'est pas chiffré ni séparé par compte : il est **vidé à la déconnexion et au
  changement de compte** (`ArtworkCacheGuard`), et à tout lancement de l'app sans compte
  connecté, pour rattraper un vidage interrompu. Une relance de l'app ou une session expirée
  le gardent.

## Conséquences

- Une pochette déjà affichée reste visible hors-ligne, app relancée comprise. Une pochette
  jamais affichée sur l'appareil (bas d'une longue liste jamais parcouru) ne l'est pas : rien
  n'est téléchargé d'avance.
- Le système peut vider le dossier de cache s'il manque de place : les pochettes sont alors
  retéléchargées au retour du réseau.
- Les images gardées disent ce que l'utilisateur a consulté : donnée personnelle notée au
  registre (T5) et à la cartographie RGPD, effacée avec la session.
