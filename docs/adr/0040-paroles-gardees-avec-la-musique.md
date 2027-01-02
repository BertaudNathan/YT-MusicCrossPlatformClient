# ADR 0040 — Paroles gardées avec la musique

- Statut : accepté
- Date : 2027-01-02

## Contexte

Les paroles sont demandées à chaque écoute, et un titre téléchargé n'en a pas sans réseau
(US-LYRICS-03). Une demande coûte deux à quatre requêtes à YouTube Music, parfois une à LRCLIB.

## Décision

**Sur l'appareil, avec les téléchargements**

- Une table `download_lyrics` dans la base chiffrée de l'espace (ADR 0006) : une ligne par
  titre, supprimée avec son téléchargement, invisible des autres comptes.
- Demandées une par une, après l'audio, au lancement et au retour du réseau : aussi pour les
  titres téléchargés avant cette version. Un échec ne dit rien et ne touche pas le
  téléchargement.
- L'absence de paroles est gardée 30 jours, puis vérifiée à nouveau.
- Réglage « Télécharger les paroles avec les titres », activé par défaut. Le couper ne
  supprime rien.
- Les paroles d'un titre non téléchargé ne sont pas gardées : sans son audio, elles ne servent
  à rien hors ligne.

**Sur un serveur privé, avec son cache audio (ADR 0033)**

- Même choix de l'hébergeur et même dossier : sans cache audio, rien n'est gardé.
- Seulement les paroles **minutées** : les autres, ou leur absence, peuvent encore s'améliorer
  et sont redemandées.
- Un fichier JSON par titre et par langue (celle de la mention de la source), relu comme une
  entrée externe ; abîmé, il est supprimé. 20 000 fichiers au plus, les moins récemment lus
  partent d'abord. Ils ne comptent pas dans la limite de taille de l'audio.
- Le jeton est toujours vérifié avant ; aucun compte ni adresse IP n'est gardé.

## Conséquences

- Des paroles corrigées plus tard à la source ne changent pas sur l'appareil ni sur ce serveur
  tant qu'elles y sont gardées.
- Le dossier du serveur montre aussi de quels titres les paroles ont été lues, comme il montre
  les titres écoutés.
- L'espace occupé affiché dans l'app compte l'audio, pas les paroles (quelques Ko par titre).
- Base locale en version 16.
