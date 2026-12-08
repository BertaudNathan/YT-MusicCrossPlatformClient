# Cahier de recette — Connexion et compte

Scénarios obligatoires de [auth.md](../conventions/auth.md). Format : [tests.md](../conventions/tests.md).

## REC-AUTH-001 — Aucun contenu accessible sans compte, y compris par lien profond

Priorité : critique | Plateformes : toutes | Test auto : app/test/core/routing/app_router_test.dart (test widget ; E2E `integration_test` à venir)

Préconditions : aucun compte connecté sur l'appareil.

Étapes :

1. Lancer l'app.
2. Web : saisir directement l'adresse `/home` dans la barre d'adresse. Mobile : ouvrir un lien
   profond vers `/home`.
3. Se connecter.

Résultat attendu :

- Étape 1 : l'écran de connexion s'affiche, aucun contenu n'est visible.
- Étape 2 : l'app reste sur l'écran de connexion ; l'adresse devient `/?from=%2Fhome`.
- Étape 3 : l'app ouvre la page demandée (`/home`).
- Une adresse mémorisée externe (`/?from=https://exemple.org`) n'est jamais suivie : après
  connexion, l'app ouvre l'accueil.

Critères d'accessibilité : le bouton de connexion est le premier élément focalisable ; il est
annoncé « Se connecter avec YouTube Music » par le lecteur d'écran.

Statut : ☐ OK ☐ KO — Version / date / testeur
