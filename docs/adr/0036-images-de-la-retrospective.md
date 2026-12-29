# ADR 0036 — Images de la rétrospective trouvées sur l'appareil

- Statut : accepté
- Date : 2026-12-29

## Contexte

La rétrospective (US-STATS-04) montre les artistes et les titres de l'année. L'historique
d'écoute ne garde ni photo ni pochette ([stats.md](../conventions/stats.md)). Demander au serveur
la page des artistes les plus écoutés lui apprendrait le classement, alors que les données
d'écoute ne quittent pas l'appareil.

## Décision

- **Rien de plus n'est enregistré** avec une écoute.
- Les images sont cherchées dans l'espace chiffré du compte : titres aimés, playlists ouvertes,
  téléchargements, artistes enregistrés. Leur adresse est revalidée à la lecture.
- Pochette inconnue : la miniature de la vidéo (`i.ytimg.com`), déduite de l'identifiant du
  titre. Photo inconnue : la pochette du titre de l'artiste le plus écouté dans l'année.
- **Le serveur de l'app n'est jamais interrogé** pour ces images.
- Elles passent par le cache des pochettes
  ([ADR 0026](0026-pochettes-gardees-sur-l-appareil.md)).

## Conséquences

- Un artiste découvert par la recherche, sans titre dans la bibliothèque, est montré par une
  pochette et non par sa photo.
- Google reçoit, sans compte ni jeton, la demande des images qui ne sont pas dans le cache,
  comme pour toute pochette affichée : ni rang, ni nombre d'écoutes.
- Hors connexion, une image absente du cache est remplacée par un pictogramme.
