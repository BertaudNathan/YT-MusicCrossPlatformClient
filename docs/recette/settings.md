# Cahier de recette — Réglages d'affichage

Scénarios de US-SETTINGS-01 à 03 ([cahier des charges](../cahier-des-charges.md),
[ADR 0014](../adr/0014-reglages-d-affichage-de-l-appareil.md)). Format :
[tests.md](../conventions/tests.md).

## REC-I18N-002 — Choisir la langue de l'app (persistante après redémarrage)

Priorité : haute | Plateformes : toutes | Test auto : app/test/features/settings/presentation/settings_page_test.dart, app/test/core/routing/settings_route_test.dart, app/test/app_test.dart

Préconditions : utilisateur connecté, système en anglais.

Étapes :

1. Sur l'accueil, toucher « Settings ».
2. Dans « Language », toucher « Français ».
3. Fermer l'app, la relancer ; se déconnecter.
4. Dans « Paramètres », toucher « Langue du système ».

Résultat attendu :

- Étape 1 : la page des réglages s'ouvre ; « System language » est sélectionné. Chaque langue
  est écrite dans sa propre langue : « English », « Français ».
- Étape 2 : toute l'app passe en français tout de suite, sans relance, y compris le
  mini-lecteur.
- Étape 3 : l'app redémarre en français dès le premier écran, et l'écran de connexion reste
  en français. Les contrôles du système (notification, écran verrouillé) sont en français.
- Étape 4 : l'app revient en anglais.

Critères d'accessibilité : chaque langue est un bouton radio annoncé avec son état
(« sélectionné ») ; le titre de section « Langue » est annoncé comme titre.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-SETTINGS-001 — Choisir le thème

Priorité : haute | Plateformes : toutes | Test auto : app/test/features/settings/presentation/, app/test/app_test.dart, app/test/core/ui/tokens/app_palette_test.dart

Préconditions : utilisateur connecté, système en thème clair, sans contraste élevé.

Étapes :

1. Dans les paramètres, choisir « Sombre », puis « Clair ».
2. Choisir « Système », puis passer le système en thème sombre.
3. Choisir « Contraste élevé » ; passer le système en clair puis en sombre.
4. Revenir à « Système » et activer le contraste élevé du système (Windows : Thèmes de
   contraste ; Android : Texte à contraste élevé ; iOS/macOS : Augmenter le contraste).
5. Fermer l'app, la relancer.

Résultat attendu :

- Étape 1 : l'app passe en sombre puis en clair tout de suite, quel que soit le système.
- Étape 2 : l'app suit le système et passe en sombre.
- Étape 3 : texte noir sur blanc, ou blanc sur noir, suivant le système ; chaque texte a un
  contraste d'au moins 7:1.
- Étape 4 : l'app passe en contraste élevé d'elle-même.
- Étape 5 : le thème choisi est là dès le premier écran, sans éclair d'un autre thème.

Critères d'accessibilité : contraste ≥ 4.5:1 dans tous les thèmes, ≥ 7:1 en contraste élevé ;
l'état sélectionné n'est jamais porté par la couleur seule (bouton radio rempli).

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-SETTINGS-002 — Réduire les animations

Priorité : moyenne | Plateformes : toutes | Test auto : app/test/features/settings/presentation/reduced_motion_test.dart, app/test/app_test.dart

Préconditions : utilisateur connecté, un titre en lecture, animations actives dans le
système.

Étapes :

1. Dans les paramètres, activer « Réduire les animations ».
2. Revenir à l'accueil ; ouvrir le lecteur plein écran, déplier la file d'attente.
3. Désactiver le réglage, puis activer la réduction des animations du système.

Résultat attendu :

- Étape 1 : l'interrupteur est annoncé « activé ».
- Étape 2 : les pages changent sans glisser ; la file apparaît sans glisser.
- Étape 3 : les animations restent réduites : le système l'emporte.

Statut : ☐ OK ☐ KO — Version / date / testeur
