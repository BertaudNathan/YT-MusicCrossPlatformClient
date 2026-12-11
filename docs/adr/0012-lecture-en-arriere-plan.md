# ADR 0012 — Lecture en arrière-plan et contrôles du système

- Statut : accepté
- Date : 2026-12-11

## Contexte

US-PLAYER-02 demande que la lecture continue écran verrouillé ou app en arrière-plan, avec
les contrôles du système : écran verrouillé et notification (Android, iOS), touches média et
fenêtre média du système sur desktop ; titre, artiste et pochette affichés. Sans service de
premier plan, Android coupe l'app peu après sa mise en arrière-plan ; iOS la suspend si elle
ne déclare pas jouer de l'audio.

## Décision

- **`audio_service` 0.18.19** (MIT), déjà prévu par le cahier des charges : service de
  premier plan et notification sur Android, écran verrouillé et centre de contrôle sur iOS et
  macOS. Sur desktop, ses implémentations **`audio_service_win`** 0.1.0 (MIT, contrôles média
  de Windows, SMTC) et **`audio_service_mpris`** 0.2.1 (MIT, MPRIS sous Linux) se branchent
  seules. Écarté : `smtc_windows`, pont Rust à compiler, Windows seulement.
- **Port de domaine** `SystemMediaControls` : `show(NowPlaying)`, `clear()` et un flux de
  `MediaCommand` (lire, pause, suivant, précédent, arrêter, se déplacer). L'adaptateur
  `AudioServiceControls` est le seul à importer `audio_service` ; `NoSystemMediaControls`
  sert aux tests, au web et en repli si l'initialisation échoue (la lecture marche alors au
  premier plan).
- **`SystemControlsLink`** (application) relie la session de lecture du compte connecté aux
  contrôles : il ne les met à jour qu'à un changement de titre, d'état, de durée ou de « titre
  suivant », ou après un saut de position de plus de 2 s (le système fait avancer la position
  seul). « Arrêter » met en pause. Le lien vit avec la coquille des pages du compte : à la
  déconnexion, les contrôles sont retirés.
- **Disposition Android 13+** : le système dessine la carte (pochette en fond, lecture,
  barre de position entre précédent et suivant). À sa droite, deux actions personnalisées :
  « J'aime » (sans effet tant que les « J'aime » n'existent pas, bouton déjà placé) et
  « Lecture aléatoire », dont l'icône montre l'état. Icônes vectorielles Material
  (`res/drawable/media_*`, Apache-2.0), gardées au build par `res/raw/keep.xml`. Windows et
  Linux n'affichent pas ces deux actions.
- **Initialisation** dans `main`, avant `runApp` (exigence d'`audio_service`), avec les
  libellés dans la langue de l'appareil. `MainActivity` hérite d'`AudioServiceActivity`
  (moteur Flutter partagé avec le service).
- **Permissions Android** : `WAKE_LOCK`, `FOREGROUND_SERVICE`,
  `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, service `mediaPlayback` et récepteur des boutons
  média ; pas de `POST_NOTIFICATIONS` (les notifications de session média en sont exemptées).
  iOS : `UIBackgroundModes` `audio`. Un test vérifie ces déclarations.
- **Pochette** : `audio_service` la télécharge dans le cache disque de l'app
  (`flutter_cache_manager`) pour la notification. Ce cache révèle les titres écoutés : il est
  vidé à chaque retrait des contrôles (déconnexion, changement de compte).

## Conséquences

- Android garde l'app en vie pendant la lecture (notification permanente) ; en pause, le
  service quitte le premier plan et le système peut fermer l'app.
- Le titre en cours est visible écran verrouillé : c'est le comportement attendu d'un lecteur
  de musique, réglable par l'utilisateur dans les paramètres du système.
- Les libellés des contrôles suivent la langue de l'appareil au lancement, pas un changement
  de langue fait ensuite dans l'app.
- Web : aucun contrôle, la lecture y est reportée (ADR 0011).
