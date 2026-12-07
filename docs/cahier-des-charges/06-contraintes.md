# 6. Contraintes

Chaque section résume l'exigence et renvoie au fichier de conventions qui la détaille et fait
foi.

## 6.1 RGPD et vie privée

Détail : [rgpd.md](../conventions/rgpd.md), [stats.md](../conventions/stats.md).

**Principe** : seul l'utilisateur peut relier ses données d'écoute à sa personne ; ni le
serveur, ni les mainteneurs, ni un tiers.

| Donnée | Finalité | Base légale | Lieu | Conservation |
|---|---|---|---|---|
| Jetons OAuth Google | accéder au compte YouTube Music | exécution du service demandé | appareil (stockage sécurisé) | jusqu'à la déconnexion |
| Historique d'écoute local | statistiques et rétrospective | exécution du service (fonction demandée ; données qui ne quittent pas l'appareil ; information à l'installation, désactivable) | appareil (base chiffrée) | année en cours + précédente par défaut (1, 2 ou 5 ans) |
| Écoutes envoyées à YouTube | historique et recommandations du compte | exécution du service (comportement attendu d'un client YouTube Music ; désactivable) | Google | règles du compte Google |
| Bibliothèque et playlists en cache | consultation hors-ligne | exécution du service | appareil | tant que l'espace du compte existe |
| Coffre de statistiques (opt-in) | synchronisation entre appareils | consentement explicite | serveur, chiffré de bout en bout | même durée que l'historique ; supprimé après 2 ans d'inactivité |
| Journaux serveur | sécurité et diagnostic | intérêt légitime | serveur (UE) | 30 jours, IP tronquée, sans jeton ni identifiant |

Exigences :

- **Bases légales** : un réglage activé par défaut ne vaut pas consentement au sens du
  RGPD ; les deux usages activés par défaut reposent donc sur l'exécution du service, et seul
  le coffre (opt-in) repose sur le consentement. À valider lors de la rédaction du registre.
- **Minimisation** : une écoute ne contient ni appareil, ni localisation, ni IP, ni identifiant
  de compte ; aucun identifiant de compte en clair sur le disque.
- **Aucun traceur** : pas d'analytics, de publicité ni de SDK tiers ; rapports de crash opt-in
  et anonymes ; web sans ressource tierce ni cookie non essentiel.
- **Droits exercés dans l'app**, sans contacter personne : accès et portabilité (export JSON
  et CSV), effacement (une écoute, une année, tout), opposition (chaque réglage), information
  (politique de confidentialité publique, FR et EN).
- **Documentation** : registre des traitements et cartographie des données dans
  `docs/rgpd/`, mis à jour par toute PR qui ajoute ou déplace une donnée personnelle.
- **Limite assumée** : la protection entre comptes d'un même appareil est applicative ; une
  personne contrôlant totalement l'appareil déverrouillé pourrait extraire les clés.

## 6.2 Sécurité

Détail : [securite.md](../conventions/securite.md), [auth.md](../conventions/auth.md).
Référentiels : OWASP Top 10, OWASP MASVS L1 / MASTG (mobile), OWASP API Security Top 10
(serveur).

- **Contrôle d'accès** : garde centrale dans le routeur ; le serveur refuse toute requête sans
  jeton valide ; espaces locaux cloisonnés et chiffrés par compte.
- **Données au repos** : jetons en Keychain / Keystore ; base SQLCipher ; téléchargements
  AES-256-GCM, exclus des sauvegardes cloud.
- **Données en transit** : HTTPS uniquement, aucun trafic en clair autorisé (Android, iOS) ;
  liste blanche des hôtes appelés.
- **Entrées** : validées à la frontière (value objects côté app, Pydantic côté serveur), y
  compris les liens profonds et les opérations de l'outbox au moment du rejeu.
- **Journaux** : logger centralisé qui expurge jetons, emails et identifiants ; aucun `print`.
- **Serveur** : limitation de débit par client, CORS restreint, en-têtes de sécurité,
  WebSocket authentifié et cloisonné.
- **Chaîne d'approvisionnement** : dépendances verrouillées et auditées en CI, actions épinglées
  par SHA, builds signés, secrets uniquement dans GitHub Secrets.
- **Processus** : modélisation des menaces par feature dans son ADR ; `/security-review` avant
  toute PR touchant auth, réseau ou stockage.

## 6.3 Accessibilité

Détail : [accessibilite.md](../conventions/accessibilite.md). Référentiel : **RGAA 4.1 /
WCAG 2.2 niveau AA**.

- Contraste ≥ 4,5:1 pour le texte, ≥ 3:1 pour le gros texte et les composants ; thèmes clair,
  sombre et contraste élevé conformes ; vérifié par test sur chaque paire de couleurs.
- Cibles tactiles ≥ 48×48 dp ; alternative à chaque geste complexe (glisser-déposer).
- Nom accessible sur chaque élément interactif ; changements d'état annoncés.
- Texte agrandi à 200 % sans perte ; navigation complète au clavier avec focus visible.
- Information jamais portée par la couleur seule ; animations réductibles ; aucun
  défilement automatique imposé (rétrospective, paroles).
- **Vérification** : 4 tests d'accessibilité Flutter sur chaque page, scénarios de recette au
  lecteur d'écran (TalkBack, VoiceOver, NVDA), audit manuel des parcours principaux avant 1.0
  et déclaration d'accessibilité publique.

## 6.4 Internationalisation

Détail : [i18n.md](../conventions/i18n.md).

- Anglais (repli) et français ; langue du système détectée, choix manuel persistant ; ajout
  d'une langue par simple fichier ARB.
- Aucune chaîne visible en dur ; dates, durées et nombres formatés selon la langue ; mise en
  page compatible avec les langues de droite à gauche ; textes jusqu'à 40 % plus longs.

## 6.5 Hors-ligne

Détail : [offline.md](../conventions/offline.md).

- Base locale = source de vérité de l'interface ; écritures différées par outbox, rejouées
  dans l'ordre et idempotentes ; conflits signalés, jamais de perte silencieuse.
- Session existante utilisable sans réseau ; contenu téléchargé lisible jusqu'à 30 jours sans
  validation en ligne de la session.
- Web : hors-ligne limité à la consultation (pas de téléchargement audio), annoncé à
  l'utilisateur.

## 6.6 Performance et compatibilité

Cibles : BNF-01 à BNF-04 de [01](01-contexte-et-besoins.md). Les listes longues sont
virtualisées, les pochettes mises en cache, les calculs de statistiques faits hors du fil
d'interface.

## 6.7 Qualité et méthode

Détail : [CLAUDE.md](../../CLAUDE.md), [tests.md](../conventions/tests.md),
[ci-cd.md](../conventions/ci-cd.md), [git.md](../conventions/git.md).

- TDD strict ; couverture ≥ 90 % (100 % pour le domaine et les cas d'usage).
- Fonctions ≤ 30 lignes, classes ≤ 200, fichiers ≤ 300, ≤ 4 paramètres positionnels,
  vérifiés automatiquement.
- Le domaine ne dépend d'aucun framework ; dépendances entre couches vérifiées par test.
- Composants d'interface réutilisables et documentés dans le design system.
- Cahier de recette : un scénario par comportement utilisateur, automatisé en E2E quand
  c'est possible.

## 6.8 Contraintes juridiques et de cadre

- **Cadre pédagogique** ; YouTube Music n'a pas d'API publique : l'accès passe par une
  bibliothèque non officielle, ce qui expose aux risques R1 à R3 ([07](07-risques.md)).
- **Pas d'export de fichiers audio** : les téléchargements ne sont lisibles que par l'app.
- **Marques** : ni le nom, ni le logo, ni l'identité visuelle de YouTube ou de Spotify (pas de
  reprise de « Wrapped ») ; nom et visuels propres au projet.
- **Licences** : chaque dépendance a une licence compatible, vérifiée à son ajout.
