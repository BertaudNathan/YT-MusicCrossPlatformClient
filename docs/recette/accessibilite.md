# Cahier de recette — Accessibilité

Scénarios de US-A11Y-01 à 04 ([cahier des charges](../cahier-des-charges.md),
[audit](../accessibilite/audit-1.0.md)). Format : [tests.md](../conventions/tests.md).

## REC-A11Y-001 — Tout faire au clavier, avec un focus visible

Priorité : haute | Plateformes : Windows, macOS, Linux, web | Test auto : app/test/core/ui/components/focus_ring_test.dart, app/test/core/ui/components/linked_text_test.dart, app/test/features/legal/presentation/legal_page_test.dart, app/test/features/stats/presentation/stats_keyboard_scroll_test.dart, app/test/features/library/presentation/playlist_image_crop_test.dart

Préconditions : utilisateur connecté, un artiste dont la biographie contient un lien.

Étapes :

1. Parcourir l'accueil, la bibliothèque et les paramètres avec Tab.
2. Cliquer n'importe où avec la souris, puis appuyer sur Tab.
3. Ouvrir la politique de confidentialité ; appuyer sur Page suivante jusqu'en bas.
4. Ouvrir l'artiste ; aller au lien de sa biographie avec Tab, puis Entrée.
5. Modifier une playlist, choisir une image ; la déplacer et l'agrandir avec les boutons.

Résultat attendu :

- Étape 1 : un contour net entoure chaque élément atteint, dans tous les thèmes.
- Étape 2 : le contour disparaît au clic et revient avec Tab.
- Étape 3 : la page défile jusqu'à la date de mise à jour.
- Étape 4 : le lien est en surbrillance, puis s'ouvre dans le navigateur.
- Étape 5 : l'image bouge dans le sens demandé et s'arrête à ses bords.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-A11Y-002 — Lire une confirmation en texte agrandi

Priorité : haute | Plateformes : Android, iOS | Test auto : app/test/core/ui/components/confirm_dialog_test.dart

Préconditions : utilisateur connecté, taille du texte du système à 200 %.

Étapes :

1. Sur l'accueil, toucher « Se déconnecter ».
2. Faire défiler la fenêtre ; cocher la suppression des données.
3. Toucher « Annuler ».

Résultat attendu :

- Tout le texte se lit en faisant défiler ; rien n'est coupé.
- La case s'atteint et se coche ; les deux boutons restent toujours visibles.
- Étape 3 : rien n'est supprimé.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-A11Y-003 — Utiliser l'app web avec un lecteur d'écran

Priorité : haute | Plateformes : web | Test auto : app/test/core/ui/web_semantics_test.dart, app/test/core/routing/document_title_test.dart, app/test/core/ui/components/app_heading_test.dart

Préconditions : NVDA ou VoiceOver actif, navigateur ouvert sur l'app.

Étapes :

1. Charger l'app sans rien toucher d'autre.
2. Passer de titre en titre (touche H avec NVDA).
3. Ouvrir une page légale, puis revenir.

Résultat attendu :

- Étape 1 : le contenu est lu tout de suite, sans activer de bouton caché.
- Étape 2 : le titre de la page est de niveau 1, ses parties de niveau 2.
- Étape 3 : l'onglet porte le nom de la page, puis de nouveau celui de l'app.

Statut : ☐ OK ☐ KO — Version / date / testeur
