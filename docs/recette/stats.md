# Cahier de recette — Statistiques

Scénarios de US-STATS-03 ([cahier des charges](../cahier-des-charges.md), règles de calcul :
[stats.md](../conventions/stats.md)). Format : [tests.md](../conventions/tests.md).

## REC-STATS-004 — Minutes, top artistes et top titres de l'année

Priorité : critique | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/stats/domain/yearly_stats_test.dart, app/test/features/stats/presentation/stats_page_test.dart, app/test/core/routing/stats_route_test.dart

Préconditions : utilisateur connecté, historique d'écoute accepté et vide.

Étapes :

1. Depuis l'accueil, ouvrir les paramètres, puis « Voir les statistiques » tout en bas.
2. Écouter un titre A deux fois pendant 1 minute, un titre B d'un autre artiste une fois
   pendant 3 minutes, et un titre C pendant 10 secondes ; rouvrir la page.
3. Couper le réseau et rouvrir la page.
4. Toucher un artiste du classement, réseau rétabli.
5. Dans les paramètres, arrêter l'enregistrement sans supprimer l'historique ; rouvrir la page.
6. Supprimer l'historique enregistré ; rouvrir la page, puis « Ouvrir les paramètres ».

Résultat attendu :

- Étape 1 : rien sur l'accueil ne mène aux statistiques ; la page affiche « Aucune écoute cette année pour l'instant ».
- Étape 2 : 5 minutes écoutées, et la date de la première écoute. Titres : A (2 écoutes) puis
  B (1 écoute) ; C n'y est pas. Artistes : celui de B, puis celui de A, puis celui de C
  (« Moins d'une minute »).
- Étape 3 : la page est identique.
- Étape 4 : la page de l'artiste s'ouvre.
- Étape 5 : les mêmes chiffres, et la mention que l'enregistrement est arrêté.
- Étape 6 : « L'historique d'écoute est désactivé » ; le bouton ramène aux
  paramètres.

Critères d'accessibilité : le lecteur d'écran lit chaque ligne d'un seul tenant (rang, nom,
nombre) et ignore les barres ; les intertitres sont annoncés comme des titres ; avec un texte
agrandi à 200 %, rien n'est coupé.

Statut : ☐ OK ☐ KO — Version / date / testeur
