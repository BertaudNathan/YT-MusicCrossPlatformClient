# ADR 0041 — Pause quand YouTube bloque le serveur

- Statut : accepté
- Date : 2027-01-02

## Contexte

Après beaucoup de demandes rapprochées, YouTube refuse l'adresse IP du serveur (« HTTP 429 »,
« Sign in to confirm you're not a bot »). Tous les titres échouent alors. Le serveur répondait
502 comme pour une panne passagère : l'app essayait toute la playlist, un titre toutes les deux
secondes, et chaque essai repartait vers YouTube, ce qui peut prolonger le blocage.

## Décision

**Serveur**

- Un refus de ce type met la résolution des flux en pause : 15 minutes, puis le double à chaque
  nouveau refus, 2 heures au plus. Pendant la pause, YouTube ne reçoit aucune demande de flux.
- Après la pause, un seul titre sert d'essai ; les autres attendent son résultat, une minute au
  plus. Un succès remet la pause à zéro.
- Réponse **503** `youtube_blocked` avec `Retry-After`, aussi pour `HEAD`, qui n'a pas de corps.
- Les titres déjà résolus ou gardés par le serveur (ADR 0033) restent lisibles.
- La pause est en mémoire : un redémarrage l'oublie.

**App**

- Lecture : message clair et arrêt, sans essayer les titres suivants. S'il y a plus loin dans la
  file un titre téléchargé, la lecture y passe, comme hors connexion.
- Téléchargements : les titres restent en attente et sont redemandés ensemble 15 minutes plus
  tard, au retour du réseau ou au lancement.

Le blocage n'est pas contourné : ni cookies d'un compte, ni changement d'adresse IP.

## Conséquences

- Une seule pause pour tous les utilisateurs d'un serveur : ils partagent son adresse IP.
- La lecture peut reprendre jusqu'à 2 heures après la fin réelle du blocage.
- La recherche, les pages et les paroles ne sont pas mises en pause : YouTube Music les servait
  encore pendant le blocage observé.
