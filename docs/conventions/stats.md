# Historique d'écoute, statistiques et rétrospective

Usages possibles de chaque écoute, chacun avec son propre réglage :

| Usage | Réglage | Défaut |
|---|---|---|
| Remonter l'écoute dans l'historique du compte YouTube (recommandations, Recap) | « Partager mon historique d'écoute avec YouTube » | absent : envoi exclu de cette version, aucune API officielle ne le permet (US-STATS-01, ADR 0018, 0035) |
| Conserver l'écoute en base locale pour les statistiques de l'app | « Enregistrer mon historique d'écoute dans l'app » | demandé à chaque compte à sa première ouverture ; rien n'est enregistré sans accord (ADR 0035) |
| Synchroniser l'historique entre mes appareils (chiffré de bout en bout) | « Synchronisation chiffrée des statistiques » | **désactivé** (opt-in) |

## Règles métier (domaine, Dart pur, 100 % testé)

- `ListeningEvent` : une écoute = `eventId` (UUID v4 aléatoire), `trackId`, titre, artistes
  (id + nom, instantané au moment de l'écoute), `startedAt` (UTC) + décalage horaire local,
  `listenedDuration`, et si l'écoute compte (`qualified`, décidé à l'écoute, ADR 0034).
  **Rien d'autre** : ni appareil, ni localisation, ni adresse IP, ni
  identifiant de compte.
- `listenedDuration` = temps réellement audible : pauses exclues, sauts (seek) non comptés,
  lecture en arrière-plan incluse. Clips vidéo comptés comme des écoutes.
- `QualifiedPlay` (écoute qui compte) : ≥ 30 s écoutées, ou titre entier (à 1 s près) s'il
  dure moins de 30 s.
- Envoi à YouTube : **exclu de cette version** (US-STATS-01), rien n'est envoyé. Si une voie
  officielle s'ouvre : uniquement pour une `QualifiedPlay`, au travers de l'outbox (hors-ligne → envoyé
  au retour du réseau). La date réelle est gardée en local même si YouTube enregistre la date
  d'envoi.
- Dans ce cas, un historique YouTube mis en pause dans le compte Google serait détecté si
  possible et signalé dans les paramètres ; les statistiques locales continuent de fonctionner.

## Statistiques annuelles (`YearlyStats`)

- Année = année civile **dans le fuseau local au moment de l'écoute**.
- **Minutes écoutées** = somme des `listenedDuration` de l'année (toutes écoutes), arrondie
  à la minute inférieure.
- **Top 5 titres** = classés par nombre de `QualifiedPlay`, départage par durée cumulée puis
  par écoute la plus récente. Un titre sans aucune `QualifiedPlay` n'y figure pas.
- **Top 5 artistes** = classés par durée cumulée ; un titre à plusieurs artistes crédite la
  durée complète à chacun ; départage par nombre de `QualifiedPlay`. Un artiste est reconnu à
  sa page ; crédité sans page, il est rattaché à la seule page connue sous ce nom. Deux
  homonymes ne sont jamais confondus.
- Disponibles en continu (« depuis le 1er janvier ») et pour les années conservées.
- Calculées **uniquement sur l'appareil**. Le calcul de référence est dans le domaine
  (`YearlyStatsCalculator`) ; si une requête SQL agrégée est utilisée pour la performance,
  elle est testée contre le calcul de référence sur les mêmes jeux de données.
- Fonctionne entièrement hors-ligne.
- Écran accessible : chaque graphique a une alternative textuelle (liste ordonnée lisible
  par lecteur d'écran), aucune information portée par la couleur seule.

## Rétrospective annuelle (« Mon année en musique »)

- Expérience façon « story » générée **uniquement depuis les données locales** de l'espace
  du compte : minutes écoutées, top 5 artistes, top 5 titres, puis écran récapitulatif.
  Ne dépend ni du réseau ni du Recap officiel de YouTube. Nom et visuels propres à l'app
  (pas de reprise de la marque ou de l'identité visuelle « Wrapped » de Spotify).
- Disponible à partir du 1er décembre pour l'année en cours, et à tout moment pour les années
  conservées. Données conservées à la déconnexion ([auth.md](auth.md)) : la rétrospective reste
  disponible à la reconnexion. Accessible **uniquement connecté au compte concerné** (pas
  d'exception à la règle 9 du CLAUDE.md), y compris hors-ligne avec une session existante.
- Données incomplètes signalées honnêtement (ex. « Historique enregistré depuis le 12 mars »,
  ou enregistrement désactivé une partie de l'année).
- Accessibilité : défilement **manuel** (pas d'avancement automatique imposé, WCAG 2.2.2),
  animations désactivables, chaque carte lisible par lecteur d'écran, contrastes vérifiés
  sur les fonds colorés.
- Quatre cartes toujours présentes, dans cet ordre ; un classement vide dit pourquoi. Ouverte
  depuis la page des statistiques, jamais mise en avant ailleurs.
- Photos des artistes et pochettes : l'historique n'en garde aucune. Elles viennent de ce que
  l'appareil connaît déjà, sinon de la miniature de la vidéo ; le classement n'est jamais
  envoyé au serveur pour les obtenir ([ADR 0036](../adr/0036-images-de-la-retrospective.md)).
- Une couleur par carte (`AppGradient`, contraste 7:1). Les éléments entrent à l'arrivée sur la carte
  (`Entrance`), en moins de cinq secondes ; aucune animation en boucle (WCAG 2.2.2).
- Partage facultatif sous forme d'image générée sur l'appareil, à l'initiative de
  l'utilisateur, **sans nom, email ni photo de compte** : enregistrée ou passée au partage du
  système, sans SDK de réseau social (US-STATS-05).

## Synchronisation chiffrée de bout en bout (opt-in)

But : retrouver ses statistiques sur tous ses appareils **sans que le serveur puisse savoir
à qui elles appartiennent ni les lire**.

- À l'activation, l'appareil génère une `StatsKey` aléatoire (256 bits) et un `VaultId`
  aléatoire (UUID v4), **sans lien avec le compte Google**. Stockés en stockage sécurisé.
- Ajout d'un appareil : transfert de la clé par **QR code** affiché sur un appareil déjà
  configuré, ou par une **clé de récupération** (texte) que l'utilisateur conserve. La clé
  ne transite jamais par le serveur.
- Le serveur ne stocke que des lots d'événements chiffrés AES-256-GCM (nonce aléatoire,
  taille complétée par padding fixe), indexés par `VaultId`.
- Les requêtes du coffre **n'envoient jamais le jeton Google** ni aucun identifiant de
  compte ; elles sont authentifiées par une preuve dérivée de la clé (HKDF), dont le serveur
  ne garde que le hash. Le `VaultId` n'est jamais envoyé sur une requête authentifiée Google.
- Endpoint du coffre séparé, sans journalisation d'adresse IP. Limite connue et documentée :
  une corrélation par horodatage/IP au niveau réseau reste théoriquement possible.
- Fusion côté client par `eventId` (idempotente). Perte de la clé = données du coffre
  irrécupérables (assumé, expliqué à l'utilisateur).
- Désactivation : suppression du coffre côté serveur (preuve de clé) puis de la clé locale.

## Scénarios de recette obligatoires

- `REC-STATS-004` top 5 artistes/titres et minutes conformes à un jeu d'écoutes connu.
- `REC-STATS-007` statistiques d'une année précédente gardée.
- `REC-STATS-006` rétrospective générée hors-ligne après déconnexion/reconnexion, identique à celle d'avant la déconnexion.

Réservés à US-STATS-01, à ne pas dérouler tant qu'elle est exclue :

- `REC-STATS-001` une écoute de plus de 30 s apparaît dans l'historique sur music.youtube.com.
- `REC-STATS-002` une écoute de moins de 30 s n'y apparaît pas mais compte dans les minutes.
- `REC-STATS-003` écoutes hors-ligne envoyées au retour du réseau.
- `REC-STATS-005` partage YouTube désactivé → rien n'est envoyé.
