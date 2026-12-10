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

## REC-AUTH-002 — Connexion par code avec un compte Google

Priorité : critique | Plateformes : toutes | Test auto : app/test/features/auth/presentation/sign_in_page_test.dart, sign_in_controller_test.dart (tests widget ; E2E impossible sans compte Google réel)

Préconditions : serveur démarré avec un client OAuth configuré (`server/.env`) ; un compte
Google avec une chaîne YouTube, déclaré « utilisateur test » du projet Google Cloud ; aucun
compte connecté sur l'appareil.

Étapes :

1. Lancer l'app, appuyer sur « Se connecter avec YouTube Music ».
2. Observer le navigateur du système.
3. Dans l'app, appuyer sur « Copier le code ».
4. Dans le navigateur, coller le code, choisir le compte Google et accepter l'accès.
5. Revenir dans l'app.
6. Fermer l'app, couper le réseau, relancer l'app.

Résultat attendu :

- Étape 1 : un code (ex. `ABCD-EFGH`) s'affiche en grand, avec l'heure d'expiration et
  l'adresse de la page Google.
- Étape 2 : la page Google de saisie du code s'ouvre dans le navigateur du système, jamais
  dans une vue intégrée à l'app.
- Étape 3 : le message « Code copié » s'affiche.
- Étape 5 : en quelques secondes, sans action, l'app ouvre l'accueil (ou la page demandée
  avant la connexion, cf. REC-AUTH-001).
- Étape 6 : l'app ouvre directement l'accueil, sans redemander la connexion ni afficher
  d'erreur.
- Aucun jeton n'apparaît dans les journaux de l'app ni du serveur.

Critères d'accessibilité : le lecteur d'écran épelle le code caractère par caractère
(« A B C D - E F G H ») ; le message d'attente est annoncé sans déplacer le focus ; tous les
boutons font au moins 48 × 48 dp.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-AUTH-003 — Échecs de la connexion par code

Priorité : haute | Plateformes : toutes | Test auto : app/test/features/auth/application/await_device_sign_in_test.dart, app/test/features/auth/presentation/sign_in_page_test.dart

Préconditions : comme REC-AUTH-002.

Étapes :

1. Afficher un code, puis refuser l'accès sur la page Google.
2. Appuyer sur « Obtenir un nouveau code », puis ne rien saisir jusqu'à l'heure d'expiration.
3. Appuyer sur « Obtenir un nouveau code », puis se connecter avec un compte Google sans
   chaîne YouTube.
4. Arrêter le serveur et appuyer sur « Obtenir un nouveau code ».
5. Afficher un code, couper le réseau quelques secondes, le rétablir, puis valider le code.

Résultat attendu :

- Étape 1 : « L'accès a été refusé sur la page Google… » et le bouton « Obtenir un nouveau
  code ».
- Étape 2 : « Le code a expiré avant d'être saisi… ».
- Étape 3 : « Ce compte Google n'a pas de chaîne YouTube… » ; aucune session n'est enregistrée.
- Étape 4 : « Pas de connexion au serveur… » ; l'app ne plante pas.
- Étape 5 : la coupure passagère n'interrompt pas l'attente ; la connexion aboutit.
- Dans tous les cas, aucun écran de contenu n'est accessible.

Critères d'accessibilité : chaque message d'échec est annoncé par le lecteur d'écran ; le
bouton « Obtenir un nouveau code » reste atteignable au clavier.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-AUTH-004 — Relance hors-ligne avec une session existante

Priorité : critique | Plateformes : toutes | Test auto : app/test/features/auth/application/session_keeper_test.dart, app/test/features/auth/presentation/auth_controller_test.dart

Préconditions : un compte connecté (REC-AUTH-002), connexion faite depuis plus d'une heure
(jeton d'accès expiré).

Étapes :

1. Fermer l'app, couper le réseau (ou arrêter le serveur).
2. Relancer l'app.
3. Rétablir le réseau, fermer et relancer l'app.

Résultat attendu :

- Étape 2 : l'app ouvre directement l'accueil, sans message d'erreur ni demande de
  reconnexion.
- Étape 3 : l'app ouvre l'accueil ; le serveur reçoit `POST /v1/auth/refresh` puis
  `GET /v1/me`, tous deux en 200 : le jeton a été rafraîchi sans rien demander.
- Aucun jeton n'apparaît dans les journaux de l'app ni du serveur.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-AUTH-005 — Jeton révoqué : reconnexion au même compte sans perte

Priorité : critique | Plateformes : toutes | Test auto : app/test/features/auth/application/session_keeper_test.dart, app/test/core/routing/app_router_test.dart

Préconditions : un compte connecté (REC-AUTH-002), app fermée, réseau disponible.

Étapes :

1. Sur <https://myaccount.google.com/permissions>, retirer l'accès accordé à l'application.
2. Relancer l'app, à condition que la connexion date de plus d'une heure (sinon, attendre
   l'expiration du jeton d'accès, ou relancer après une heure).
3. Appuyer sur « Se connecter avec YouTube Music » et valider le code avec le même compte.

Résultat attendu :

- Étape 2 : l'app affiche l'écran de connexion avec « Votre session a expiré. Reconnectez-vous
  avec `<nom de la chaîne>` pour reprendre là où vous en étiez : rien n'a été perdu. » Aucun
  écran de contenu n'est accessible, y compris par lien profond.
- Étape 3 : l'app rouvre l'accueil (ou la page demandée avant l'expiration).
- Un serveur injoignable pendant l'étape 2 ne provoque jamais l'expiration : seul un refus
  de Google la déclenche.

Critères d'accessibilité : le message d'expiration est lu par le lecteur d'écran avant le
bouton de connexion.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-AUTH-009 — Déconnexion : jetons effacés et accès révoqué

Priorité : critique | Plateformes : toutes | Test auto : app/test/features/auth/application/sign_out_test.dart, app/test/features/home/presentation/home_page_test.dart, app/test/core/routing/app_router_test.dart, server/tests/api/test_auth_routes.py

Préconditions : un compte connecté (REC-AUTH-002), serveur joignable.

Étapes :

1. Sur l'accueil, appuyer sur « Se déconnecter » (icône en haut de l'écran), puis sur Annuler.
2. Appuyer de nouveau sur « Se déconnecter », puis confirmer.
3. Sur <https://myaccount.google.com/permissions>, chercher l'application.
4. Fermer et relancer l'app.
5. Se reconnecter, couper le réseau, se déconnecter, puis relancer l'app.

Résultat attendu :

- Étape 1 : la boîte « Se déconnecter ? » explique ce qui sera effacé ; Annuler ne change rien.
- Étape 2 : l'app revient immédiatement à l'écran d'accueil public ; le serveur reçoit
  `POST /v1/auth/revoke` (204), sans jeton dans son journal.
- Étape 3 : l'application n'a plus accès au compte.
- Étape 4 : l'app s'ouvre sur l'écran d'accueil public, sans session.
- Étape 5 : la déconnexion hors-ligne est immédiate et la relance ne rouvre pas la session ;
  l'accès peut alors être retiré depuis le compte Google (étape 3).
- La case « Supprimer aussi mes données de cet appareil » reste décochée : les données
  locales sont conservées (effacement : REC-AUTH-008).

Critères d'accessibilité : le bouton est annoncé « Se déconnecter » ; la boîte de
confirmation reçoit le focus, ses deux boutons sont annoncés, Échap ou un appui à
l'extérieur l'annule.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-AUTH-008 — Déconnexion en supprimant les données de l'appareil

Priorité : critique | Plateformes : Android, iOS, Windows, macOS, Linux (pas le web en 0.2) | Test auto : app/test/features/auth/presentation/auth_controller_test.dart, app/test/features/auth/application/erase_account_space_test.dart, app/test/features/home/presentation/home_page_test.dart

Préconditions : un compte connecté (REC-AUTH-002) ; le dossier de son espace repéré
(REC-AUTH-006, étape 2).

Étapes :

1. Appuyer sur « Se déconnecter ».
2. Lire la boîte de confirmation, puis appuyer sur Annuler.
3. Appuyer de nouveau sur « Se déconnecter », cocher « Supprimer aussi mes données de cet
   appareil », puis confirmer.
4. Ouvrir le dossier privé de l'app.
5. Se reconnecter avec le même compte.

Résultat attendu :

- Étape 2 : la case est décochée par défaut et indique la place occupée (ex. « 12,3 ko
  occupés ») et ce qui sera supprimé ; Annuler ne supprime rien.
- Étape 3 : l'app revient à l'écran d'accueil public, comme pour une déconnexion simple
  (REC-AUTH-009).
- Étape 4 : le dossier `spaces\<SpaceId>` du compte a disparu ; ceux des autres comptes
  sont intacts.
- Étape 5 : l'espace repart de zéro (nouvelle clé, même dossier recréé) ; en 0.2, il ne
  contient que la date d'ouverture. Dès la 0.3, l'historique et les téléchargements effacés
  ne reviennent pas.
- Web (0.2) : la case n'est pas proposée, aucune donnée d'espace n'y étant gardée.

Critères d'accessibilité : la case est annoncée avec son libellé et la taille, son état
(cochée ou non) est annoncé, sa zone d'appui fait au moins 48 dp.

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-AUTH-006 — Changement de compte : les données d'un compte invisibles depuis l'autre

Priorité : critique | Plateformes : Android, iOS, Windows, macOS, Linux (pas le web en 0.2) | Test auto : app/test/features/auth/infrastructure/native_space_database_opener_test.dart, app/test/features/auth/infrastructure/secure_account_spaces_test.dart, app/test/features/auth/presentation/space_providers_test.dart

Préconditions : deux comptes YouTube (A et B), aucun compte connecté.

Étapes :

1. Se connecter avec A, puis fermer l'app.
2. Ouvrir le dossier privé de l'app (Windows : `%APPDATA%\io.github.bertaudnathan\ytmusic_client`).
3. Relancer l'app, se déconnecter, se connecter avec B.
4. Se déconnecter, se reconnecter avec A.

Résultat attendu :

- Étape 2 : un dossier `spaces\<64 caractères hexadécimaux>\space.sqlite` ; aucun nom de
  dossier ni de fichier ne contient l'identifiant de chaîne, le nom ou l'adresse e-mail de A.
  Le fichier ne commence pas par `SQLite format 3` et ne s'ouvre pas dans un outil SQLite
  ordinaire (chiffré).
- Étape 3 : un second dossier, différent, apparaît pour B.
- Étape 4 : A retrouve son dossier (aucun nouveau dossier n'est créé).
- En 0.2, l'espace ne contient encore que la date de dernière ouverture : l'isolement de
  l'historique et des téléchargements sera vérifié par ce scénario dès qu'ils existeront
  (0.3 et suivantes).

Statut : ☐ OK ☐ KO — Version / date / testeur

## REC-AUTH-010 — Changer de compte ou de chaîne (compte de marque)

Priorité : haute | Plateformes : toutes | Test auto : app/test/core/routing/app_router_test.dart, app/test/features/home/presentation/home_page_test.dart (E2E impossible sans compte Google réel)

Préconditions : serveur démarré (REC-AUTH-002) ; un compte Google avec au moins deux chaînes
YouTube (sa chaîne personnelle et un compte de marque), déclaré « utilisateur test » ;
connecté avec la chaîne personnelle.

Étapes :

1. Sur l'accueil, lire le titre de la barre.
2. Appuyer sur « Changer de compte », puis sur Annuler.
3. Appuyer de nouveau sur « Changer de compte », puis confirmer.
4. Sur la page Google, saisir le nouveau code, choisir le même compte Google puis le compte
   de marque, et accepter l'accès.
5. Revenir dans l'app.
6. Refaire les étapes 3 à 5 en choisissant la chaîne personnelle.

Résultat attendu :

- Étape 1 : le nom de la chaîne connectée ; le lecteur d'écran annonce « Connecté en tant que
  `<nom>` ».
- Étape 2 : la boîte « Changer de compte ? » nomme la chaîne et précise que ses données restent
  sur l'appareil ; Annuler ne change rien.
- Étape 3 : l'écran du code s'affiche directement, avec un nouveau code, et la page Google
  s'ouvre ; l'accès précédent est révoqué (REC-AUTH-009, étape 3).
- Étape 4 : Google propose le choix entre les chaînes du compte.
- Étape 5 : l'accueil affiche le nom du compte de marque ; un nouvel espace local est créé
  (REC-AUTH-006, étape 3).
- Étape 6 : la chaîne personnelle retrouve son espace, aucun nouveau dossier n'est créé.

Critères d'accessibilité : le bouton est annoncé « Changer de compte » ; la boîte de
confirmation reçoit le focus et Échap l'annule.

Statut : ☐ OK ☐ KO — Version / date / testeur
