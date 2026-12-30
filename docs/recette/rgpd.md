# Cahier de recette — Vie privée et RGPD

Scénarios obligatoires de [rgpd.md](../conventions/rgpd.md). Format : [tests.md](../conventions/tests.md).

## REC-RGPD-001 — Export de l'historique et des statistiques

Priorité : critique | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/stats/application/export_listening_test.dart, app/test/features/stats/infrastructure/listening_export_files_test.dart, app/test/features/stats/presentation/listening_export_test.dart

Préconditions : connecté, enregistrement activé, plusieurs titres écoutés, app en français ;
sur ordinateur, recommencer l'étape 3 avec l'app en anglais.

Étapes :

1. Dans les paramètres, toucher « Exporter mes données d'écoute », lire la fenêtre, annuler.
2. Recommencer, choisir « Tout (JSON) » et un dossier ; ouvrir le fichier.
3. Faire de même avec « Historique (CSV) », puis « Statistiques (CSV) » ; ouvrir les deux dans
   un tableur.
4. Choisir un fichier, puis fermer la fenêtre du système sans enregistrer.
5. Passer en mode avion et exporter de nouveau.
6. Arrêter l'enregistrement sans supprimer l'historique, puis exporter de nouveau.
7. Avec un compte qui n'a rien écouté, exporter.

Résultat attendu :

- Étape 1 : la fenêtre prévient que le fichier n'est pas chiffré ; rien n'est enregistré.
- Étape 2 : « Fichier enregistré » s'affiche ; le fichier contient chaque écoute gardée et les
  statistiques de chaque année, identiques à celles de l'app.
- Étape 3 : quelle que soit la langue de l'app, une ligne par écoute, à l'heure locale ; les colonnes sont séparées et les accents
  corrects ; minutes et classements identiques à ceux de l'app.
- Étape 4 : aucun message, aucun fichier.
- Étapes 5 et 6 : l'export fonctionne.
- Étape 7 : « Il n'y a encore rien à exporter » s'affiche.

Critères d'accessibilité : le lecteur d'écran annonce chaque choix avec son explication ; avec
un texte agrandi à 200 %, tout se lit en faisant défiler.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-RGPD-002 — Suppression d'une écoute, d'une année ou de tout

Priorité : critique | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/stats/application/erase_listening_test.dart, app/test/features/stats/presentation/listening_history_test.dart, app/test/features/stats/presentation/listening_settings_section_test.dart

Préconditions : connecté, enregistrement activé, plusieurs titres écoutés.

Étapes :

1. Dans les paramètres, ouvrir « Mes écoutes » et comparer la liste avec ce qui a été écouté.
2. Toucher la corbeille d'une écoute, annuler ; recommencer et confirmer.
3. Lancer un titre, attendre 15 secondes, supprimer son écoute, puis laisser jouer 30 secondes.
4. Passer au titre suivant et l'écouter 15 secondes.
5. Passer en mode avion, supprimer les écoutes de l'année et ouvrir les statistiques.
6. Écouter un titre, puis toucher « Supprimer l'historique enregistré » dans les paramètres et
   confirmer.
7. Se connecter avec un autre compte qui a un historique.

Résultat attendu :

- Étape 1 : titre, artistes, date, heure locale et temps entendu, la plus récente d'abord.
- Étape 2 : rien ne change après l'annulation ; ensuite, l'écoute disparaît de la liste et des
  statistiques, et « Écoute supprimée » s'affiche.
- Étape 3 : la lecture continue ; l'écoute supprimée ne revient pas.
- Étape 4 : le titre suivant apparaît dans la liste.
- Étape 5 : l'année est vide dans la liste et dans les statistiques.
- Étape 6 : « Historique d'écoute supprimé » s'affiche ; l'enregistrement reste activé.
- Étape 7 : l'historique de l'autre compte est intact.

Critères d'accessibilité : le lecteur d'écran annonce chaque corbeille « Supprimer cette
écoute » ; avec un texte agrandi à 200 %, tout se lit en faisant défiler.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-RGPD-003 — Durée de conservation et purge automatique

Priorité : critique | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/stats/presentation/listening_retention_test.dart, app/test/features/stats/presentation/listening_retention_choices_test.dart, app/test/features/stats/infrastructure/drift_listening_retention_store_test.dart

Préconditions : connecté sur un appareil de test, enregistrement activé ; un titre écouté en
réglant la date du système deux ans en arrière, un autre un an en arrière, un dernier cette
année. Choisir « L'année en cours et les quatre précédentes » avant de commencer.

Étapes :

1. Relancer l'app à la date du jour et ouvrir « Mes écoutes ».
2. Dans les paramètres, choisir « L'année en cours et la précédente », puis annuler.
3. Recommencer et confirmer, en mode avion ; ouvrir « Mes écoutes », puis les statistiques.
4. Arrêter l'enregistrement sans supprimer l'historique, avancer la date du système d'un an et
   relancer l'app.
5. Choisir « L'année en cours et les quatre précédentes ».
6. Se connecter avec un autre compte et ouvrir les paramètres.

Résultat attendu :

- Étape 1 : les trois années sont proposées.
- Étape 2 : la fenêtre nomme la première année gardée ; rien ne change après l'annulation.
- Étape 3 : l'année la plus ancienne a disparu des deux pages ; les deux autres sont intactes.
- Étape 4 : l'écoute la plus ancienne qui restait a été supprimée sans rien demander.
- Étape 5 : aucune question ; ce qui a été supprimé ne revient pas.
- Étape 6 : l'autre compte a sa propre durée, par défaut « L'année en cours et la précédente ».

Critères d'accessibilité : le lecteur d'écran annonce chaque durée et celle qui est choisie ;
avec un texte agrandi à 200 %, tout se lit en faisant défiler.

Statut : ☐ OK ☐ KO — Version / date / testeur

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
- La déclaration d'accessibilité indique « non conforme », la date et les limites de l'audit, ce
  qui est déjà vérifié et comment signaler un problème.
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
  « Supprimer l'historique enregistré » reste proposé ; celui du
  premier est retrouvé tel quel en revenant à lui.

Critères d'accessibilité : le lecteur d'écran annonce les deux titres de la page comme des
titres ; avec un texte agrandi à 200 %, tout se lit en faisant défiler.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-RGPD-007 — Données des autres sessions

Priorité : haute | Plateformes : Windows, Android, iOS, macOS, Linux | Test auto : app/test/features/auth/application/other_spaces_test.dart, app/test/features/auth/presentation/other_spaces_section_test.dart, app/test/features/auth/presentation/other_spaces_providers_test.dart

Préconditions : appareil de test, deux comptes A et B ; A a un historique et un titre téléchargé,
et a choisi « L'année en cours seulement » comme durée de conservation.

Étapes :

1. Connecté à A, seul compte utilisé sur l'appareil, ouvrir les paramètres.
2. Se déconnecter sans supprimer les données, se connecter à B et ouvrir les paramètres.
3. Toucher la corbeille de l'autre session, annuler, puis revenir à A.
4. Revenir à B, supprimer l'autre session en confirmant, puis se reconnecter à A.
5. Écouter un titre avec A, revenir à B, fermer l'app, avancer la date du système de treize
   mois et relancer l'app.

Résultat attendu :

- Étape 1 : aucune partie « Autres sessions sur cet appareil ».
- Étape 2 : une « Autre session », avec la date du jour et sa taille ; ni nom, ni photo.
- Étape 3 : l'historique et le téléchargement de A sont intacts.
- Étape 4 : « Données de la session supprimées » s'affiche et la ligne disparaît ; les données de
  B sont intactes ; A retrouve sa bibliothèque depuis YouTube, sans historique ni téléchargement,
  et l'app lui redemande s'il veut un historique.
- Étape 5 : l'autre session a disparu sans rien demander.

Critères d'accessibilité : le lecteur d'écran annonce chaque corbeille avec la date de la session
concernée ; avec un texte agrandi à 200 %, tout se lit en faisant défiler.

Statut : ☐ OK ☐ KO — Version / date / testeur
