# RGPD et vie privée

**Principe directeur** : seul l'utilisateur peut relier ses données d'écoute à sa personne.
Ni le serveur, ni les mainteneurs, ni un tiers ne doivent pouvoir le faire.

**Protection des données dès la conception et par défaut (art. 25)**

- Minimisation : on ne collecte que ce qu'exige une fonctionnalité visible ; tout nouveau
  champ personnel est justifié dans le registre.
- Les statistiques sont calculées et stockées sur l'appareil (base SQLCipher) ; la seule
  copie serveur possible est le coffre chiffré de bout en bout, opt-in ([stats.md](stats.md)).
- Aucun SDK d'analytics, de publicité ou de tracking. Rapports de crash : désactivés par
  défaut, opt-in, sans identifiant ni donnée d'écoute.
- Web : aucune ressource tierce chargée (polices et icônes embarquées, pas de CDN Google
  Fonts), aucun cookie non essentiel → pas de bandeau de consentement nécessaire.
- Serveur hébergé dans l'UE ; journaux sans adresse IP complète (tronquée), conservés 30 jours
  maximum, sans jeton ni identifiant de compte.

**Durées de conservation** (purge automatique, testée)

| Donnée | Lieu | Durée |
|---|---|---|
| Historique d'écoute | appareil | année en cours + année précédente par défaut (réglable : 1, 2 ou 5 années civiles, celle en cours comprise) |
| Coffre chiffré | serveur | même réglage ; supprimé à la désactivation ; coffre inactif > 2 ans supprimé |
| Jetons Google | appareil | jusqu'à déconnexion |
| Espace local d'un compte (historique, téléchargements, cache) | appareil | conservé à la déconnexion ; supprimé à la demande ou s'il n'est pas rouvert pendant la durée de conservation choisie (1, 2 ou 5 ans depuis la dernière utilisation) |
| Journaux serveur | serveur | 30 jours |
| État de synchronisation temps réel | serveur | durée de la session |

**Droits de l'utilisateur, exercés directement dans l'app (sans nous contacter)**

- Accès et portabilité : export de l'historique et des statistiques en JSON et CSV.
- Effacement : supprimer une écoute, une année, ou tout l'historique (local + coffre).
- Opposition : chaque réglage de [stats.md](stats.md) est désactivable à tout moment ; désactiver
  l'enregistrement local propose de supprimer l'existant.
- Information : écran « Politique de confidentialité » en langage clair (FR/EN), accessible
  sans être connecté (route publique), listant données, finalités, durées et destinataires
  (Google pour YouTube ; LRCLIB pour les paroles absentes ou non minutées de YouTube Music, sans rien sur
  l'utilisateur, ADR 0039 ; rien d'autre).

**Documentation obligatoire** (`docs/rgpd/`)

- `registre-traitements.md` : chaque traitement (finalité, base légale, données, durée, lieu).
- `cartographie-donnees.md` : quelles données transitent par où (appareil, serveur, Google).
- Toute PR qui ajoute, déplace ou envoie une donnée personnelle met ces fichiers à jour.

**Règles de code**

- Les données d'écoute ne sortent jamais de `features/stats/` sauf via l'outbox YouTube ou
  le coffre chiffré. Test d'architecture vérifiant qu'aucun autre module n'y accède.
- Jamais de donnée d'écoute, d'identifiant de compte ou de `VaultId` dans les logs, les
  messages d'erreur ou les rapports de crash.
- Les fixtures de test utilisent des données fictives.

## Scénarios de recette obligatoires

- `REC-RGPD-001` export JSON/CSV complet.
- `REC-RGPD-002` suppression totale (local + coffre).
- `REC-RGPD-003` purge automatique au-delà de la durée de conservation.
- `REC-RGPD-004` ajout d'un second appareil par QR code et statistiques fusionnées.
- `REC-RGPD-005` politique de confidentialité accessible sans connexion.
- `REC-RGPD-006` information et choix pour l'historique d'écoute.
- `REC-RGPD-007` espaces des autres sessions : liste, suppression, purge.
