# ADR 0016 — Qualité audio choisie par réseau, demandée au relais du serveur

- Statut : accepté
- Date : 2026-12-12

## Contexte

US-PLAYER-05 : l'auditeur choisit la qualité audio, distincte en Wi-Fi et en données
mobiles, pour maîtriser son forfait. Jusqu'ici, le relais du serveur (ADR 0011) servait
toujours le meilleur débit de YouTube.

YouTube sert plusieurs flux audio par titre : en Opus/WebM environ 50, 70 et 160 kbit/s
(formats 249, 250, 251) ; en AAC/MP4 surtout 128 kbit/s (140), parfois 48 kbit/s (139). Le
serveur choisit le flux par un sélecteur de format yt-dlp.

## Décision

### Contrat et serveur

- `GET` et `HEAD /v1/streams/{videoId}` acceptent `quality` : `low`, `normal` ou `high`
  (`high` par défaut : un client qui ne l'envoie pas reçoit le même flux qu'avant).
- Sélecteurs yt-dlp :

  | | `webm` (Opus) | `mp4` (AAC) |
  |---|---|---|
  | `high` | `bestaudio[ext=webm]/bestaudio` | `bestaudio[ext=m4a]` |
  | `normal` | `bestaudio[ext=webm][abr<=100]/bestaudio[ext=webm]/bestaudio` | `bestaudio[ext=m4a]` |
  | `low` | `worstaudio[ext=webm]/worstaudio` | `worstaudio[ext=m4a]/bestaudio[ext=m4a]` |

  En AAC, `normal` et `high` donnent souvent les mêmes 128 kbit/s : YouTube ne sert rien
  entre les deux.
- Le cache des résolutions garde une entrée par titre, format et débit.

### App

- `AudioQualityChoices` : une qualité « sans compter » (Wi-Fi, Ethernet) et une en données
  mobiles. Par défaut `high` et `normal`. Comme les réglages d'affichage (ADR 0014), elles
  valent pour l'appareil et sont gardées dans `shared_preferences`
  (`playback.quality.unmetered`, `playback.quality.mobile`), lues avant le premier écran,
  revalidées à la relecture. Ce ne sont ni des secrets ni des données de compte.
- Le réseau vient de **`connectivity_plus`** : données mobiles seulement si ni le Wi-Fi ni
  l'Ethernet n'est là. Un réseau inconnu (aucun, VPN seul, autre) compte comme le Wi-Fi :
  mieux vaut une qualité trop haute qu'une écoute dégradée sans raison.
- La qualité est relue **à chaque adresse de flux** (préparation et lecture) : elle suit le
  réseau du moment sans recréer la session. Le titre en cours garde son flux ; un
  changement s'applique à partir du titre suivant, ce que dit le réglage.
- `quality` n'est envoyé que s'il diffère de `high`, pour garder les adresses inchangées par
  défaut.

### Dépendance

`connectivity_plus` 7.3 : Flutter Community (plus.fluttercommunity.dev), licence BSD-3,
Android, iOS, macOS, Windows, Linux et web ; déjà prévu par la pile technique (CLAUDE.md).
Vérifié par `osv-scanner` dans la CI de l'app.

## Conséquences

- Le contrat OpenAPI gagne le paramètre `quality` et le schéma `AudioQuality`, compatibles
  avec les clients actuels.
- `shared_preferences` garde désormais aussi ces deux choix (ADR 0014 limitait son contenu
  aux trois choix d'affichage).
- La qualité des **téléchargements** (US-OFFLINE-03) est un réglage distinct, à venir.
- `connectivity_plus` sert aussi de base à la future sonde de connectivité
  ([offline.md](../conventions/offline.md)), qui confirmera l'accès réel au serveur.
