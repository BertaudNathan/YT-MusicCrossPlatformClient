# ADR 0021 — Choix de l'image d'une playlist avec `image_picker`

- Statut : accepté
- Date : 2026-12-23

## Contexte

Le formulaire de création et de modification d'une playlist (US-PLAYLIST-01 et 04) propose
une image. YouTube l'accepte par `playlistImages.insert` : PNG ou JPEG, carrée à 5 % près,
2 Mo ou 50 Mo au plus selon les pages de sa documentation. Le formulaire vérifie ces règles
(`PlaylistImage`, limite la plus basse : 2 Mo) mais doit recevoir les octets d'une image
choisie par l'utilisateur, sur les six plateformes.

## Décision

- **`image_picker` 1.2.4** ouvre la galerie sur Android (sélecteur de photos du système à
  partir d'Android 13) et iOS (PHPicker), le sélecteur de fichiers sur web et ordinateur
  (via `file_selector`), derrière `PlaylistImagePicker`, le seul code qui l'importe.
- Sur mobile, l'image est réduite à 1 200 px de côté au plus, en JPEG qualité 85, pour
  rester sous 2 Mo. Sur ordinateur et web, `image_picker` ne réduit pas : une image trop
  lourde est refusée avec un message clair.
- Les données complètes de la photo (lieu compris) ne sont pas demandées
  (`requestFullMetadata: false`) : iOS n'a donc pas à demander l'accès à toute la
  photothèque. Pas d'appareil photo : ni permission caméra, ni micro.
- Un accès aux photos refusé vaut un choix abandonné : le formulaire garde l'image
  actuelle.

### Dépendance

`image_picker` 1.2.4 : publié par flutter.dev (vérifié), 150/160 points pub, dernière
version il y a deux mois, licence BSD-3-Clause, Android, iOS, web, Windows, macOS et Linux.
Ses 14 paquets (dont `file_selector_*` et `cross_file`) n'ont aucune faille connue dans la
base OSV au 2026-12-23 ; vérifiés aussi par `osv-scanner` dans la CI de l'app.

### Configuration des plateformes

- iOS : `NSPhotoLibraryUsageDescription` dans `Info.plist`, exigé par l'App Store même
  avec PHPicker (texte en anglais, à traduire avec un `InfoPlist.strings`).
- macOS : droit `com.apple.security.files.user-selected.read-only` (bac à sable), en debug
  et en release.
- Android, Windows, Linux, web : rien à déclarer.

## Conséquences

- Le choix de l'image est disponible pour le formulaire ; il sert dès que les pages de
  création et de modification existent.
- Avant l'envoi de l'image au serveur : retirer les métadonnées du fichier (EXIF, dont le
  lieu de la prise de vue), qu'une image non réduite (ordinateur, web) garde, et le noter
  dans le registre RGPD.
