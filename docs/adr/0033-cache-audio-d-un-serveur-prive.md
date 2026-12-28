# ADR 0033 — Cache audio d'un serveur privé

- Statut : accepté
- Date : 2026-12-28

## Contexte

Le premier son d'un titre arrive après 7 à 9 s : résolution par yt-dlp, puis attente imposée
par YouTube ([ADR 0011](0011-lecture-relayee-par-le-serveur.md)). La personne qui héberge son
propre serveur veut que les titres déjà lus démarrent sans attendre (US-PLAYER-11). L'ADR 0011
affirme que « rien n'est conservé » : cette décision y ajoute une exception, choisie par
l'hébergeur.

## Décision

- **Désactivé par défaut**, réservé à un serveur privé. Deux variables :
  `YTM_AUDIO_CACHE_MAX_GB` (nombre entier de Go décimaux, 0 = pas de cache) et
  `YTM_AUDIO_CACHE_DIR`. Un mauvais réglage est signalé dans les journaux et le serveur démarre
  sans cache.
- **Rempli pendant le relais** : seul un `GET` du titre entier est enregistré, dans un fichier
  provisoire renommé une fois complet. Une plage partielle, un relais abandonné ou coupé, une
  taille inattendue ne laissent rien. Une préparation (`HEAD`) ne remplit pas le cache.
- **Servi sans appel à YouTube**, une fois complet, par titre, format et qualité. Le jeton est
  toujours vérifié auprès de Google avant. Rien ne change dans l'app ni dans le contrat d'API.
- **Un fichier par titre** : en-tête (type, taille, SHA-256), puis l'audio. L'empreinte est
  vérifiée à chaque demande : un fichier abîmé est supprimé et le titre relayé.
- **Limite** : les titres en cours de relais comptent entiers. Au-delà, les titres lus il y a
  le plus longtemps partent d'abord (date de modification du fichier, mise à jour à chaque
  lecture). 1 Go reste toujours libre sur le disque. Si tout supprimer ne suffisait pas, rien
  n'est supprimé et le titre est seulement relayé. Une limite baissée s'applique au démarrage.
- **Le dossier fait foi**, sans base ni index. Le cache ne compte et ne supprime que les
  fichiers qu'il a nommés. Un seul processus par dossier.
- **Vie privée** : aucun compte ni adresse IP, rien dans les journaux. Mais le dossier montre
  quels titres ont été lus sur ce serveur, et quand pour la dernière fois : créé
  par le serveur ou dans l'image Docker, il n'est lisible que par l'utilisateur du serveur
  (Linux et macOS) ; un dossier existant garde ses droits.

## Menaces

| Menace | Mesure |
|---|---|
| Chemin construit par le client | identifiant validé (11 caractères), écrit en hexadécimal ; format et qualité énumérés |
| Audio servi sans connexion | jeton vérifié avant toute lecture du cache |
| Fichier modifié sur le disque | taille, type et SHA-256 vérifiés : protège d'un fichier abîmé, pas d'une personne qui peut écrire dans le dossier |
| Disque rempli | limite, marge de 1 Go, relais en cours réservés |

## Conséquences

- Mesuré le 28/12/2026 sur un titre de 6 Mo : prêt en 0,01 s depuis le cache, contre 8,5 s
  avec YouTube.
- Un titre passé ou parcouru avant sa fin n'est pas gardé. Commencer à garder un titre peut
  en remplacer un ancien, même si l'écoute est ensuite abandonnée. Sous Windows, un titre en
  cours de lecture ne peut pas être supprimé : le nouveau titre peut alors ne pas être gardé.
- Un titre retiré de YouTube reste lisible tant qu'il est gardé.
- Garder l'audio s'écarte davantage des conditions d'utilisation de YouTube que le relais : un
  serveur public ne doit pas l'activer.
- Désactiver le cache ne vide pas le dossier : à l'hébergeur de le supprimer.
