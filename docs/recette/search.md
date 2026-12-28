# Cahier de recette — Recherche

Scénarios de US-SEARCH-01 ([cahier des charges](../cahier-des-charges.md)). Format :
[tests.md](../conventions/tests.md).

## REC-SEARCH-001 — Rechercher et entendre le nombre de résultats

Priorité : critique | Plateformes : toutes | Test auto : app/test/features/search/presentation/search_page_test.dart (test widget ; E2E `integration_test` à venir)

Préconditions : utilisateur connecté, réseau disponible, lecteur d'écran actif (TalkBack,
VoiceOver ou NVDA).

Étapes :

1. Sur l'accueil, activer le bouton « Rechercher ».
2. Saisir « daft punk » sans valider.
3. Valider (Entrée, ou « Rechercher » du clavier).

Résultat attendu :

- Étape 1 : la page de recherche s'ouvre, le champ a le focus.
- Étape 2 : les résultats se mettent à jour pendant la saisie, dès une pause de 100 ms ; un
  indicateur « Recherche en cours » apparaît, puis la liste des résultats, précédée de leur
  nombre (« 20 résultats »), que le lecteur d'écran annonce. Rien n'est ajouté aux recherches
  récentes.
- Étape 3 : « daft punk » rejoint les recherches récentes.
- Pendant chaque nouvelle recherche, les résultats de la précédente restent affichés sous une
  barre de chargement (annoncée « Recherche en cours »), sans décaler la liste.
- Effacer le texte ramène aux recherches récentes.
- Chaque résultat montre sa pochette, son titre et une ligne de détails : genre (Titre, Clip,
  Album, Artiste, Playlist), artistes, puis durée, année ou auteur. Un résultat explicite
  porte l'icône « Explicite », lue par le lecteur d'écran.
- Aucune recherche ne trouve rien : « Aucun résultat » est affiché et annoncé, avec un conseil.

Critères d'accessibilité : chaque résultat est lu d'un seul tenant ; le texte agrandi à 200 %
reste lisible (titres sur deux lignes au plus).

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-SEARCH-002 — Filtrer les résultats

Priorité : haute | Plateformes : toutes | Test auto : app/test/features/search/presentation/search_page_test.dart

Préconditions : une recherche « daft punk » affichée.

Étapes :

1. Choisir le filtre « Albums ».
2. Choisir « Tout ».

Résultat attendu :

- Étape 1 : la recherche est relancée ; seuls des albums s'affichent ; le filtre est annoncé
  « sélectionné ».
- Étape 2 : les résultats de tous genres reviennent.
- Les filtres restent utilisables au clavier (Tab, Espace) et font au moins 48 dp de haut.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-SEARCH-003 — Recherches récentes gardées sur l'appareil et effaçables

Priorité : haute | Plateformes : Android, iOS, Windows, macOS, Linux (web : le temps de la session) | Test auto : app/test/features/search/ (stockage, page)

Préconditions : compte A connecté ; aucune recherche récente.

Étapes :

1. Rechercher « daft punk », puis « stromae ». Revenir à l'accueil, rouvrir la recherche.
2. Fermer et relancer l'app, rouvrir la recherche.
3. Toucher « daft punk » dans les recherches récentes.
4. Retirer « stromae » avec son bouton, puis « Tout effacer ».
5. Rechercher « angèle » ; se déconnecter, se connecter avec un compte B, ouvrir la recherche.

Résultat attendu :

- Étapes 1 et 2 : « Recherches récentes » liste « stromae » puis « daft punk ».
- Étape 3 : « daft punk » remplit le champ ; ses résultats s'affichent aussitôt, repris du
  cache sans réseau tant qu'ils ont moins de 30 minutes (mode avion pour le vérifier), y
  compris après avoir fermé puis relancé l'app ; au-delà, redemandés au serveur.
- Étape 4 : les recherches disparaissent ; la page invite à chercher et rappelle que les
  recherches récentes restent sur l'appareil.
- Étape 5 : le compte B ne voit pas « angèle » (espace local chiffré propre au compte,
  ADR 0006). Reconnecté, le compte A la retrouve, sauf s'il a supprimé ses données à la
  déconnexion.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-SEARCH-004 — Recherche sans réseau, dans le contenu de l'appareil

Priorité : haute | Plateformes : toutes | Test auto : app/test/features/search/presentation/search_page_local_test.dart, app/test/features/search/presentation/search_controller_local_test.dart, app/test/features/search/domain/local_search_test.dart

Préconditions : utilisateur connecté ; bibliothèque synchronisée avec une playlist « Soirée
été » ; « Get Lucky » de Daft Punk téléchargé ; mode avion ; lecteur d'écran actif pour
l'étape 6.

Étapes :

1. Ouvrir la recherche et chercher « daft lucky ».
2. Toucher « Get Lucky ».
3. Chercher « soiree ete » (sans accent), puis toucher la playlist trouvée.
4. Chercher « zzz introuvable ».
5. Chercher de nouveau « daft », puis rétablir le réseau sans rien toucher.
6. En mode avion, chercher « daft » avec le lecteur d'écran.

Résultat attendu :

- Étape 1 : pas de plantage ni d'attente sans fin : « N résultats sur cet appareil » et la
  mention « Vous êtes hors connexion : seuls votre bibliothèque et vos téléchargements sont
  parcourus. » ; « Get Lucky » est en tête ; « daft lucky » rejoint les recherches récentes.
- Étape 2 : le titre téléchargé se lit.
- Étape 3 : « Soirée été » est trouvée ; sa page de la bibliothèque s'ouvre.
- Étape 4 : « Aucun résultat sur cet appareil » et « Tout le catalogue sera parcouru au retour
  de la connexion. »
- Étape 5 : quelques secondes après le retour du serveur, les résultats du catalogue
  remplacent ceux de l'appareil, sans mention.
- Étape 6 : « N résultats sur cet appareil » est annoncé.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-SEARCH-005 — Suggestions pendant la saisie

Priorité : moyenne | Plateformes : toutes | Test auto : app/test/features/search/presentation/search_page_suggestions_test.dart, app/test/features/search/presentation/search_suggestion_bar_test.dart, app/test/features/search/application/suggest_searches_test.dart, server/tests/api/test_search_suggestions_route.py

Préconditions : utilisateur connecté, « daft punk alive » dans les recherches récentes, lecteur
d'écran actif pour l'étape 4.

Étapes :

1. Ouvrir la recherche et taper « daf » sans valider.
2. Toucher la suggestion « daft punk get lucky » (ou une autre venue de YouTube Music).
3. Passer en mode avion, effacer le champ et taper « daf ».
4. Avec le lecteur d'écran, parcourir les suggestions.

Résultat attendu :

- Étape 1 : sous le champ, une rangée de suggestions : « daft punk alive » en premier, avec
  un pictogramme d'historique, puis celles de YouTube Music ; les résultats s'affichent
  dessous.
- Étape 2 : le champ prend le texte de la suggestion, ses résultats s'affichent, les
  suggestions disparaissent et la recherche rejoint les recherches récentes.
- Étape 3 : seules les recherches récentes qui commencent par « daf » sont suggérées, sans
  message d'erreur pour les suggestions.
- Étape 4 : la rangée est annoncée « Suggestions » ; « daft punk alive, recherche récente »
  pour une recherche récente ; chaque suggestion est un bouton.

Critères d'accessibilité : cibles ≥ 48 dp, contraste ≥ 4,5:1 en clair et en sombre ; chaque
suggestion s'atteint au clavier (Tab) et se lance avec Entrée ou Espace.

Statut : ☐ OK ☐ KO — Version / date / testeur
