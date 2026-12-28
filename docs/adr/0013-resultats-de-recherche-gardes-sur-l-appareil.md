# ADR 0013 — Résultats des recherches récentes gardés sur l'appareil

- Statut : accepté
- Date : 2026-12-11

## Contexte

US-SEARCH-01 rouvre une recherche récente sans réseau : ses résultats étaient gardés
30 minutes **en mémoire**, donc perdus à chaque fermeture de l'app. Sur mobile, le système
ferme souvent l'app en arrière-plan : la recherche rouverte repartait au serveur, ou
échouait hors connexion, contre la règle offline-first.

## Décision

- Les résultats d'une recherche validée sont écrits dans la **base chiffrée de l'espace du
  compte** (ADR 0006), table `kept_search_results` (schéma 3) : texte recherché en minuscules,
  filtre, langue, heure d'obtention et résultats. Une entrée par recherche, filtre et langue.
- Ils sont écrits au **format du contrat d'API** (`SearchResults`) et relus par le même
  mapper que les réponses du serveur : une ligne altérée ou d'un ancien format est ignorée.
- Ils restent servis **30 minutes** après leur obtention, comme avant. Les périmés sont
  **effacés** de la base à chaque recherche et à l'ouverture de l'espace.
- Ils sont effacés avec leur recherche récente, avec « Tout effacer » et avec l'espace.
- Le port `KeptSearchResults` a une implémentation en mémoire pour le web, qui n'a pas
  d'espace local.

## Conséquences

- Une recherche récente se rouvre sans réseau après une relance de l'app, tant qu'elle a
  moins de 30 minutes.
- Les résultats et l'heure de la recherche restent sur l'appareil, chiffrés, pendant au plus
  30 minutes d'usage de l'app. App fermée, rien ne peut les effacer : ils sont supprimés au
  lancement suivant. Le registre et la cartographie RGPD le notent.
