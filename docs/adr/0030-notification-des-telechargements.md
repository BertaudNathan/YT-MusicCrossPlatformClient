# ADR 0030 — Notification d'avancement des téléchargements

- Statut : accepté
- Date : 2026-12-27

## Contexte

Un téléchargement de playlist dure plusieurs minutes, souvent app en arrière-plan. Il faut
une notification qui montre son avancement sur Android, iOS et Windows, et qui ouvre une page
réunissant les titres en cours, en échec et téléchargés.

`background_downloader` (ADR 0028) sait notifier, mais seulement sur Android et iOS, et ne
signale pas quand on touche une notification de groupe : il ne couvre ni Windows ni
l'ouverture de la page.

## Décision

- Nouvelle dépendance : **`flutter_local_notifications`** 23.2.0 (BSD-3, éditeur vérifié
  dexterx.dev, 150 points pub, sortie récente, aucune vulnérabilité connue dans la base
  OSV). Une seule API pour Android (barre de progression), iOS (texte) et Windows
  (barre de progression des notifications toast, sans paquet MSIX).
- **Une notification par lot**, pas par titre : « Téléchargement de N titres », « x sur N ·
  p % », puis à la fin « N titres téléchargés », avec le nombre d'échecs. Un lot réunit les
  titres demandés tant qu'un d'eux attend encore ; demandés après sa fin, ils en ouvrent un
  nouveau (`DownloadBatch`).
- Elle suit l'état des téléchargements en Dart : elle n'est mise à jour que tant que l'app
  vit, au plus une fois par pour cent (et toutes les 10 s sur iOS, où chaque mise à jour
  remplace la notification). Sur Android, elle disparaît seule au bout de 10 minutes sans
  nouvelle, pour ne pas rester figée si le système arrête l'app ; les transferts, eux,
  continuent (ADR 0028).
- Discrète : canal « Téléchargements » d'importance basse sur Android, sans son ni bannière
  pendant le lot (iOS : niveau passif ; Windows : son coupé). La fin se montre.
- La permission (Android 13+, iOS) est demandée au premier téléchargement, pas au lancement.
- La toucher, app ouverte ou lancée par elle, ouvre `/downloads`, page derrière la garde de
  connexion. Sans session, la garde mène à la connexion.
- Elle ne dit que des nombres, jamais un titre ni un artiste : rien de l'écoute du compte
  n'apparaît sur l'écran verrouillé. Elle est retirée à la déconnexion.
- Web, Linux et macOS : aucune notification.

## Conséquences

- Android : compilé contre l'API 37 (exigence du paquet, `targetSdk` inchangé),
  `POST_NOTIFICATIONS` dans le manifeste, *core library desugaring* activé
  (exigence du paquet) et une icône monochrome gardée par le réducteur de ressources.
- iOS : l'`AppDelegate` devient le délégué de `UNUserNotificationCenter`. Non vérifiable
  depuis Windows : à confirmer au premier build iOS.
- Windows : l'app s'annonce avec un identifiant fixe (`appUserModelId` et GUID) ; un
  installeur MSIX futur devra garder le même.
- App tuée pendant un lot : plus de mise à jour, la page des téléchargements reste juste.
