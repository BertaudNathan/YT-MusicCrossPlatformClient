# ADR 0028 — Téléchargements en arrière-plan, chiffrés par titre

- Statut : accepté
- Date : 2026-12-27

## Contexte

US-OFFLINE-02 demande de télécharger un titre, un album ou une playlist, avec reprise après
coupure, des fichiers chiffrés lisibles uniquement par l'app et aucune URL de flux gardée
([offline.md](../conventions/offline.md)). Une playlist entière prend plusieurs minutes : le
transfert doit continuer app en arrière-plan ou fermée, ce que seul le système sait faire
(WorkManager, `URLSession`). Or ces transferts écrivent eux-mêmes leur fichier : on ne peut
pas chiffrer à la volée.

## Décision

- **Transferts : `background_downloader`** (9.8, licence BSD-3-Clause, 160/160 points pub,
  publié le 18/12/2026, aucune vulnérabilité connue d'OSV au 27/12/2026). Un téléchargeur
  maison chiffrerait à la volée, mais s'arrêterait avec l'app.
- **Adresse** : la tâche appelle `/v1/streams/{videoId}` sur notre serveur, qui relaie
  l'audio (ADR 0011). Aucune URL de YouTube n'atteint l'appareil. Deux titres à la fois, cinq
  essais, reprise par `Range`.
- **Jeton** : la tâche porte le jeton d'accès (une heure au plus), jamais celui de
  rafraîchissement ; le paquet la garde dans le dossier privé de l'app. Un jeton refusé est
  renouvelé une fois, app ouverte.
- **Clair temporaire** : l'audio arrive en clair dans `incoming_downloads/<espace>`, dossier
  privé de l'app (cache sur mobile, données de l'app sur desktop), puis il est chiffré et
  effacé dès que l'app est là pour l'apprendre. Un transfert fini app fermée reste donc en
  clair jusqu'au prochain lancement. À la déconnexion et au changement de compte, les
  transferts sont arrêtés et ce dossier effacé.
- **Format chiffré** (`SealedAudioFile`) : AES-256-GCM par blocs de 64 Kio, pour lire et se
  déplacer sans tout déchiffrer. Clé propre à chaque fichier, dérivée par HKDF-SHA256 de la
  clé de l'espace (ADR 0006), d'un sel aléatoire et de l'identifiant du titre ; numéro de bloc
  comme nonce, unique puisque la clé ne sert qu'à un fichier ; en-tête (dont la taille)
  authentifié avec chaque bloc : un fichier tronqué, réordonné ou échangé est refusé. Fichier
  abîmé : retéléchargé.
- **Rangement** : `spaces/<SpaceId>/downloads/`, noms sans lien lisible avec le titre ;
  titres, crédits et images dans la base chiffrée de l'espace. Effacer l'espace efface tout.
- **Lecture** : `LocalFirstResolver` cherche d'abord le titre sur l'appareil. Le lecteur
  système ne sait pas lire nos fichiers : `just_audio` les lui sert, déchiffrés à la demande,
  par un serveur local sur `127.0.0.1`. Android interdisant le HTTP en clair, l'app publiée
  l'autorise **vers cette seule adresse**.
- **Crédits** : un titre téléchargé avant que le serveur ne connaisse ses pages (ADR 0027) les
  reprend des titres aimés et des playlists gardées, dans la base du compte
  (`DriftDownloadCredits`), sans requête.
- **Sauvegardes** : Android refuse toute sauvegarde et tout transfert entre appareils
  (`allowBackup`, `dataExtractionRules`) ; iOS exclut `spaces/` d'iCloud au lancement.
- **Web** : pas de téléchargement ; l'interface l'explique.

## Conséquences

- Entre la réception et le chiffrement, la protection est celle du dossier privé de l'app, pas
  celle du chiffrement : un appareil rooté, ou sur desktop un autre programme du même
  utilisateur, peut lire ce fichier.
- Pendant la lecture, une autre app de l'appareil pourrait demander l'audio au serveur local si
  elle devinait son port et l'identifiant aléatoire (UUID) de la source. Rien d'autre n'y est
  exposé, et rien n'est servi hors lecture d'un titre téléchargé.
- Sur desktop, un transfert s'arrête avec l'app et reprend au lancement suivant.
- Une session expirée app fermée interrompt les transferts restants ; ils reprennent à
  l'ouverture.
- Un titre téléchargé pour deux playlists n'est gardé qu'une fois : le supprimer depuis l'une
  le retire aussi de l'autre.
- Espace occupé et limite de stockage : ADR 0032 (US-OFFLINE-04). Wi-Fi uniquement et qualité
  propre aux téléchargements : ADR 0029 (US-OFFLINE-03). Notification d'avancement et page
  des téléchargements : ADR 0030.
