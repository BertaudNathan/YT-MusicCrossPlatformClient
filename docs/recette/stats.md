# Cahier de recette — Statistiques

Scénarios de US-STATS-03, 04 et 06 ([cahier des charges](../cahier-des-charges.md), règles de calcul :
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

## REC-STATS-006 — Rétrospective « Mon année en musique »

Priorité : critique | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/stats/domain/retrospective_test.dart, app/test/features/stats/presentation/retrospective_page_test.dart, app/test/core/routing/retrospective_route_test.dart

Préconditions : utilisateur connecté, historique d'écoute accepté, des écoutes cette année ;
date de l'appareil en décembre (sur un appareil de test, la changer avant d'ouvrir la page).

Étapes :

1. Ouvrir les statistiques, puis « Mon année en musique ».
2. Attendre une minute sans rien toucher, puis parcourir les quatre cartes avec les flèches et
   en balayant ; noter leur contenu.
3. Se déconnecter en gardant les données de l'appareil, se reconnecter au même compte, couper
   le réseau et rouvrir la rétrospective.
4. Réduire les animations dans les paramètres et changer de carte.
5. Sur un appareil réglé en novembre, ouvrir les statistiques.

Résultat attendu :

- Étape 1 : première carte, avec un éventail de pochettes, les minutes de l'année qui montent
  jusqu'au bon nombre et la date de la première écoute.
- Étape 2 : rien n'avance tout seul ; minutes, top artistes, top titres, puis récapitulatif,
  avec les mêmes chiffres que la page des statistiques. Chaque carte a sa couleur ; chaque
  artiste a sa photo (ou la pochette de son titre le plus écouté) et chaque titre sa pochette.
  Les flèches s'arrêtent aux deux bouts.
- Étape 3 : contenu identique à celui noté à l'étape 2. Les images effacées à la déconnexion
  sont remplacées par un pictogramme jusqu'au retour du réseau.
- Étape 4 : la carte change d'un coup, tout y est déjà en place.
- Étape 5 : aucun bouton « Mon année en musique » pour l'année en cours.

Critères d'accessibilité : chaque changement annonce le numéro et le titre de la carte ; les
flèches se touchent et s'utilisent au clavier ; textes lisibles en clair, en sombre et en
contraste élevé ; avec un texte agrandi à 200 %, la carte défile et rien n'est coupé.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-STATS-007 — Statistiques d'une année précédente

Priorité : moyenne | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/stats/presentation/stats_page_years_test.dart, app/test/features/stats/infrastructure/listening_store_test.dart

Préconditions : utilisateur connecté, historique d'écoute accepté, des écoutes l'année
dernière et cette année (sur un appareil de test, changer la date du système avant d'écouter).

Étapes :

1. Ouvrir les statistiques : relever l'année choisie.
2. Choisir l'année dernière, puis revenir à l'année en cours.
3. Arrêter l'enregistrement sans supprimer l'historique ; choisir l'année dernière.
4. Supprimer l'historique et rouvrir la page.

Résultat attendu :

- Étape 1 : l'année en cours est choisie ; les deux années sont proposées.
- Étape 2 : chaque année a ses minutes, ses classements et sa date de début.
- Étape 3 : la mention « L'enregistrement est arrêté » n'apparaît que sur l'année en cours.
- Étape 4 : plus aucun choix d'année.

Critères d'accessibilité : l'année choisie est annoncée « sélectionnée » et porte une coche ;
chaque année est une cible d'au moins 48×48 dp.

Statut : ☐ OK ☐ KO — Version / date / testeur
