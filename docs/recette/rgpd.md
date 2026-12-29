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

## REC-RGPD-006 — Information et choix pour l'historique d'écoute

Priorité : critique | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/stats/presentation/, app/test/core/routing/listening_notice_route_test.dart

Préconditions : un compte jamais connecté sur l'appareil, un second compte disponible.

Étapes :

1. Se connecter avec le premier compte.
2. Ouvrir la politique de confidentialité depuis la page affichée, puis revenir.
3. Choisir « Enregistrer mon historique », écouter un titre une minute, relancer l'app.
4. Dans les paramètres, désactiver « Enregistrer mon historique d'écoute dans l'app », puis
   annuler.
5. Le désactiver de nouveau, cocher « Supprimer aussi l'historique déjà enregistré », puis
   « Arrêter ».
6. Changer de compte et choisir « Ne pas enregistrer » ; ouvrir les paramètres.

Résultat attendu :

- Étape 1 : la page « Vos données restent sur cet appareil » s'affiche avant tout contenu ;
  les deux réponses ont la même importance.
- Étape 2 : le retour ramène à la question, toujours sans réponse.
- Étape 3 : l'accueil s'affiche ; la question n'est plus posée après la relance.
- Étape 4 : le réglage reste activé.
- Étape 5 : le réglage est désactivé et « Historique d'écoute supprimé » s'affiche ; la
  lecture en cours continue.
- Étape 6 : la question est posée au second compte ; son réglage est désactivé, et
  « Supprimer l'historique enregistré » est proposé sans avoir à le réactiver ; celui du
  premier est retrouvé tel quel en revenant à lui.

Critères d'accessibilité : le lecteur d'écran annonce les deux titres de la page comme des
titres ; avec un texte agrandi à 200 %, tout se lit en faisant défiler.

Statut : ☐ OK ☐ KO — Version / date / testeur
