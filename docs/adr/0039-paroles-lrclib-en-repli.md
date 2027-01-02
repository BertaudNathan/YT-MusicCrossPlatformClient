# ADR 0039 — Paroles : LRCLIB en repli de YouTube Music

- Statut : accepté
- Date : 2027-01-02

## Contexte

Les paroles viennent de YouTube Music (US-LYRICS-01), qui les obtient de Musixmatch ou de
LyricFind. Sur 80 chansons courantes, 11 n'en ont pas, surtout des mixes et des instrumentaux.
Mais des artistes indépendants en manquent pour de vraies chansons, que
[LRCLIB](https://lrclib.net/docs) a, souvent minutées : base ouverte, gratuite et sans clé.

## Décision

- **Seulement en repli** : LRCLIB n'est interrogé que si YouTube Music connaît le titre et n'a
  pas ses paroles, ou les a sans minutage (US-LYRICS-02). Dans ce second cas, seules des paroles
  minutées remplacent les siennes.
- **Par le serveur** : LRCLIB reçoit un titre et un artiste, et l'adresse IP du serveur ; ni
  compte, ni jeton, ni adresse de l'utilisateur, ni identifiant YouTube.
- **Jamais les paroles d'une autre chanson** : ces textes viennent de bénévoles. On garde ceux
  du même titre (sans ses invités, « feat. X »), du même artiste et de la même durée à 3
  secondes près ; un remix n'est pas l'original. Dans le doute, aucune parole.
- Les paroles minutées passent avant les autres, puis la durée la plus proche.
- Une vidéo mise en ligne par un utilisateur est cherchée d'après son titre
  (« Artiste - Titre »).
- **Une panne de LRCLIB vaut une absence de paroles** : elle est journalisée sans le titre.

## Conséquences

- LRCLIB est un nouveau destinataire : politique de confidentialité, registre et cartographie
  à jour. La source est citée sous les paroles.
- Un titre sans paroles, ou sans minutage, attend une requête de plus, 8 secondes au pire.
- Limite de LRCLIB : environ 90 requêtes par minute pour tout le serveur, assez pour un serveur
  personnel. Au-delà, demander une clé de serveur.
- Écarté : Musixmatch en direct (clé, offre payante, et déjà la source de YouTube Music) ;
  Genius (texte à extraire de ses pages).
