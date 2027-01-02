# Mode hors-ligne (offline-first)

**Principe** : la base locale (`drift`) est la **source de vérité de l'interface**. Les
repositories exposent des `Stream` lus depuis la base ; un service de synchronisation
rafraîchit la base depuis le serveur quand le réseau est là. L'UI ne sait pas d'où viennent
les données.

**Ce qui fonctionne sans réseau**

| Fonctionnalité | Comportement hors-ligne |
|---|---|
| Lecture | Titres et playlists téléchargés ; file d'attente filtrée sur le contenu disponible |
| Bibliothèque, playlists, albums, artistes | Consultation des dernières données synchronisées |
| Créer/modifier une playlist, liker, ajouter à la bibliothèque | Appliqué localement tout de suite, mis en file d'envoi |
| Paroles | Téléchargées avec le titre (synchronisées si disponibles), sauf réglage contraire (ADR 0040) |
| Pochettes | Cache disque persistant |
| Recherche | Dans le contenu local uniquement (téléchargements, bibliothèque), avec mention explicite ; relancée vers le catalogue au retour du réseau |
| Accueil / recommandations | Dernière version en cache, datée |
| Historique d'écoute | Enregistré localement, envoyé au retour du réseau |
| Indisponible | Recherche catalogue, paroles des titres non téléchargés, radio (la file finie ne se prolonge pas), streaming non téléchargé, sync temps réel |

**Crédits des titres gardés**

- Tout titre gardé sur l'appareil (bibliothèque, playlists ouvertes, file de lecture, file
  d'envoi, téléchargements) garde avec lui ses artistes (nom, identifiant,
  photo) et son album (nom, identifiant), au format de `Credit`, revalidés à la relecture.
  Afficher ses artistes, la fenêtre « Voir les artistes » ou ouvrir une page gardée ne
  demande **aucune requête** au serveur, et marche sans réseau (ADR 0027).
- Les images (pochettes, photos d'artistes) suivent le cache disque des pochettes (ADR 0026) ;
  celles des titres téléchargés sont gardées dans la base de l'espace et survivent à la
  déconnexion (ADR 0028).

**Écritures hors-ligne (pattern outbox)**

- Toute modification produit un `PendingChange` persistant (opération, cible, horodatage,
  identifiant d'idempotence) appliqué immédiatement en local (mise à jour optimiste).
- Au retour du réseau, la file est rejouée dans l'ordre ; chaque opération est idempotente.
- Les playlists sont synchronisées par **opérations** (ajout, retrait, déplacement), pas par
  écrasement de la liste complète. Conflit (ex. playlist supprimée ailleurs) : l'opération
  est abandonnée et l'utilisateur est prévenu, jamais de perte silencieuse.
- Erreur temporaire : nouvel essai avec backoff exponentiel. Erreur définitive : marquée en
  échec et visible dans l'UI.

**Téléchargements**

- Uniquement en ligne ; les URL de flux expirent (quelques heures) : **ne jamais persister
  une URL de flux**, seulement le fichier.
- Fichiers chiffrés AES-256-GCM, clé dans `flutter_secure_storage`, stockés dans le dossier
  privé de l'app (exclu des sauvegardes cloud). Lisibles uniquement par l'app.
- YouTube bloque le serveur (503) : les titres restent en attente et sont redemandés 15 minutes
  plus tard, sans passer en échec (ADR 0041).
- Transferts par `background_downloader`, en arrière-plan : l'audio attend en clair dans un
  dossier privé de l'app, le moins longtemps possible, avant d'être chiffré ; déconnexion et
  changement de compte arrêtent les transferts et effacent ce dossier (ADR 0028).
- Options : qualité propre aux téléchargements et Wi-Fi uniquement (par défaut ; exigé par
  le système sur Android et iOS, ADR 0029), quota de stockage avec éviction LRU (jamais un
  titre du même lot ; confirmation avant toute suppression due à une limite baissée,
  ADR 0032), suppression par titre, par playlist ou de tout, espace occupé affiché.
- Les téléchargements appartiennent à l'espace local du compte ([auth.md](auth.md)) : **conservés à la
  déconnexion**, de nouveau lisibles à la reconnexion du même compte, invisibles des autres.
- Vérification d'intégrité (tag GCM) à la lecture ; fichier corrompu → re-téléchargement.
- Un téléchargement garde les crédits de son titre (artistes avec photo, album) et sa
  pochette, comme tout titre gardé ci-dessus : rien n'est redemandé pour l'afficher. S'il a été
  demandé avant que le serveur ne connaisse ces crédits, il les reprend de la bibliothèque à
  la synchronisation suivante, dans la base locale.
- Hors connexion, la lecture passe d'un titre téléchargé au suivant ; un titre hors d'atteinte
  donne un seul message, jamais un par titre de la file.

**Connectivité**

- `connectivity_plus` ne garantit pas l'accès à Internet : l'état « en ligne » est confirmé
  par une sonde vers le serveur. État exposé dans le domaine (`ConnectivityStatus`).
- Jeton expiré hors-ligne : le contenu local reste accessible ; rafraîchissement au retour.

**Web** : hors-ligne limité. Service worker pour le shell de l'app, base `drift` WASM, mais
pas de téléchargement audio (quota navigateur, pas de stockage sécurisé fiable). L'UI
l'indique clairement.

**UX hors-ligne**

- Bandeau persistant « Hors connexion » (icône + texte, annoncé au lecteur d'écran à chaque
  changement d'état).
- Contenu non disponible : désactivé **et** expliqué (texte, pas seulement grisé).
- Indicateur de modifications en attente de synchronisation, avec détail consultable.

## Scénarios de recette obligatoires

Exécutés en mode avion sur appareil réel.

- `REC-OFFLINE-001` lecture d'une playlist téléchargée.
- `REC-OFFLINE-002` modification de playlist hors-ligne puis synchronisation au retour du réseau.
- `REC-OFFLINE-003` perte de réseau pendant la lecture d'un titre non téléchargé (message clair, pas de crash).
- `REC-OFFLINE-004` bandeau hors connexion annoncé au lecteur d'écran.
- `REC-OFFLINE-005` déconnexion puis reconnexion hors-ligne au même compte : les téléchargements sont de nouveau lisibles.
