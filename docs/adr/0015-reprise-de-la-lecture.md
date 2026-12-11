# ADR 0015 — Point de reprise de la lecture gardé dans l'espace du compte

- Statut : accepté
- Date : 2026-12-11

## Contexte

US-PLAYER-06 demande que la lecture reprenne là où on l'avait laissée au relancement de
l'app : même file, même titre, même position. Jusqu'ici la file de lecture vivait en mémoire
seulement et était oubliée à la fermeture (registre, traitement T7).

Garder la file sur l'appareil, c'est garder ce que l'utilisateur écoutait : une donnée
personnelle, à protéger comme les recherches récentes (ADR 0013), et à ne jamais montrer à
un autre compte du même appareil (US-AUTH-07).

## Décision

- Un seul **point de reprise** (`ResumePoint`) par compte : la file (titres avec ce que le
  lecteur affiche, ordre d'avant l'aléatoire, répétition), la position du titre en cours, et
  la position dans ce titre. Chaque enregistrement remplace le précédent.
- Il est gardé dans la **base chiffrée de l'espace du compte** (ADR 0006), en JSON dans la
  table des réglages de l'espace (`player_resume_point`) : pas de nouvelle table ni de
  migration pour une seule ligne. Sur le web, sans espace, il reste en mémoire : rien n'est
  repris au relancement.
- **Jamais d'adresse de flux** : elles expirent ([offline.md](../conventions/offline.md)).
  Le flux est redemandé quand l'utilisateur relance la lecture.
- Enregistré à chaque changement de titre, de file ou d'état (lecture, pause), et toutes les
  **10 secondes** d'écoute entre deux : une app tuée en pleine lecture reprend au plus 10 s
  en arrière, sans écrire en continu dans la base.
- Au lancement, le lecteur retrouve la file **en pause** à la position enregistrée : rien
  n'est chargé ni demandé au réseau avant que l'utilisateur lance la lecture, qui reprend
  alors à cette position. Se déplacer dans le titre avant de lancer change seulement la
  position de reprise. Si une lecture a déjà commencé, le point enregistré est ignoré.
- Le point relu est **revalidé** (version du format, identifiants de titres, pochettes
  servies par Google en HTTPS, position positive, ordre d'avant l'aléatoire cohérent). Un
  point illisible est ignoré : le lecteur reste vide plutôt que de reprendre une file
  fausse.
- Le stockage suit le **compte connecté** : changer de compte en donne un autre, et pendant
  l'ouverture de l'espace d'un compte, la base du précédent n'est jamais utilisée.

## Conséquences

- La valeur `ArtworkUrl` (pochette validée) passe de la recherche à `core/domain` : la
  recherche et le lecteur la partagent.
- La file n'est plus seulement en mémoire : registre (T5, T7), cartographie et glossaire
  mis à jour. Elle est supprimée avec l'espace du compte (déconnexion avec suppression des
  données, purge des espaces).
- Hors ligne, la file s'affiche quand même ; lancer la lecture d'un titre non téléchargé
  échoue avec le message habituel (REC-PLAYER-003).
- Reprise sur un autre appareil : hors périmètre, c'est US-SYNC-01.
