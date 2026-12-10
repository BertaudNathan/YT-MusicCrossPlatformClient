# Cahier de recette — Vie privée et RGPD

Scénarios obligatoires de [rgpd.md](../conventions/rgpd.md). Format : [tests.md](../conventions/tests.md).

## REC-RGPD-005 — Pages légales accessibles sans connexion

Priorité : critique | Plateformes : toutes | Test auto : app/test/core/routing/app_router_test.dart, app/test/core/routing/auth_redirect_test.dart, app/test/features/legal/presentation/legal_page_test.dart

Préconditions : aucun compte connecté sur l'appareil.

Étapes :

1. Lancer l'app : l'écran d'accueil s'affiche.
2. Appuyer sur « Politique de confidentialité », lire la page, puis appuyer sur Retour.
3. Faire de même avec « Mentions légales » et « Déclaration d'accessibilité ».
4. Web : saisir directement l'adresse `/legal/privacy`, puis appuyer sur Retour dans l'app.
5. Passer l'app (ou le système) en anglais et rouvrir une page légale.
6. Se connecter, puis ouvrir `/legal/notice` (web) ou un lien profond équivalent.

Résultat attendu :

- Étapes 2 et 3 : chaque page s'ouvre sans demander de connexion ; Retour ramène à l'accueil.
- La politique de confidentialité nomme le responsable, les données traitées (compte YouTube,
  jetons Google), le serveur relais, les destinataires (Google seulement), la base légale,
  les durées et les droits, avec un lien vers la CNIL.
- Les mentions légales nomment l'éditeur, le directeur de la publication, le contact (issues
  GitHub) et les hébergeurs.
- La déclaration d'accessibilité indique « non conforme » (aucun audit réalisé), ce qui est
  déjà vérifié et comment signaler un problème.
- Étape 4 : la page s'ouvre directement ; Retour mène à l'accueil.
- Étape 5 : tout le texte, y compris la date de mise à jour, est en anglais.
- Étape 6 : la page reste accessible une fois connecté.
- Le texte peut être sélectionné et copié (adresses citées).

Critères d'accessibilité : le lecteur d'écran annonce chaque intertitre comme un titre et
permet de naviguer de titre en titre ; avec un texte agrandi à 200 %, rien n'est coupé ;
le bouton Retour est annoncé « Retour ».

Statut : ☐ OK ☐ KO — Version / date / testeur
