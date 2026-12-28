# ADR 0020 — Accès au serveur confirmé par une sonde

- Statut : accepté
- Date : 2026-12-17

## Contexte

US-OFFLINE-05 demande de dire clairement quand l'app est hors connexion. `connectivity_plus`
ne dit que si l'appareil a un réseau, pas s'il mène au serveur : Wi-Fi sans Internet, portail
captif, serveur arrêté. Une requête qui échoue pour une autre raison (jeton expiré, quota) ne
doit pas faire croire à une coupure.

## Décision

- `ConnectivityStatus` (`online`, `offline`) vient de `ConnectivityWatch`, dans le domaine de
  `core` : sans réseau, hors connexion tout de suite ; avec un réseau, le serveur est sondé
  par `GET /v1/health` (5 secondes au plus), puis de nouveau toutes les 30 secondes tant qu'il
  ne répond pas. Une réponse tardive à une sonde dépassée par un changement de réseau est
  ignorée ; un même état n'est jamais signalé deux fois.
- La sonde ne porte ni jeton ni donnée personnelle ; elle n'est pas faite quand le serveur
  répond déjà.
- Le bandeau « Hors connexion » s'affiche au-dessus du mini-lecteur, sur toutes les pages du
  compte, icône et texte ; chaque changement est annoncé au lecteur d'écran (« De nouveau en
  ligne » au retour), sauf « en ligne » au lancement.
- Le retour au serveur, ou un lancement en ligne, rejoue la file d'envoi (ADR 0019).

## Conséquences

- Les échecs des requêtes ne changent pas l'état : une coupure survenue sans changement de
  réseau n'est vue qu'au prochain changement ou au lancement. À revoir si la recette le montre.
- Le contenu indisponible hors connexion est expliqué par le bandeau et par les messages de
  chaque page (bibliothèque, playlist, recherche) ; les titres non téléchargés seront
  désactivés avec les téléchargements (US-OFFLINE-02 à 04).
