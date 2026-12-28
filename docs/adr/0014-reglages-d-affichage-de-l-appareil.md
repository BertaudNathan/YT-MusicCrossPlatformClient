# ADR 0014 — Réglages d'affichage gardés par l'appareil, hors des espaces de compte

- Statut : accepté
- Date : 2026-12-11

## Contexte

US-SETTINGS-01 à 03 laissent choisir la langue, le thème (système, clair, sombre, contraste
élevé) et la réduction des animations. Ces choix doivent valoir **dès le premier écran**, y
compris l'accueil et la connexion, avant qu'un compte soit ouvert. Ce sont souvent des
besoins d'accessibilité : une personne malvoyante ne doit pas affronter un écran sans
contraste élevé pour se connecter.

Les préférences existantes (file du plein écran dépliée) vivent dans la base chiffrée de
l'espace du compte (ADR 0006). Cette base n'est ouverte qu'après la connexion, et elle
n'existe pas sur le web.

## Décision

- Les réglages d'affichage sont gardés **par l'appareil**, pour tous les comptes, dans les
  préférences de la plateforme via **`shared_preferences`** (API `SharedPreferencesAsync`) :
  `display.language` (`fr`, `fr_CA`, absente = langue du système), `display.theme`
  (`system`, `light`, `dark`, `highContrast`), `display.reduceMotion` (booléen).
- Ils sont **lus avant la première image** (`main.dart`) : pas d'éclair d'un autre thème ou
  d'une autre langue au lancement. Un choix s'applique tout de suite, puis est enregistré ;
  si l'enregistrement échoue, il vaut jusqu'à la fermeture de l'app.
- Chaque valeur relue est **validée** à la frontière (`AppLocale.create`, `ThemeChoice.parse`,
  type vérifié) : une valeur illisible ou d'un autre type redevient celle par défaut.
- `shared_preferences` n'accueille **jamais** de secret ni de donnée de compte
  ([securite.md](../conventions/securite.md)) : seulement ces trois choix d'affichage.
- Le contraste élevé ou la réduction des animations **demandés par le système** l'emportent
  toujours sur le choix fait dans l'app.

### Dépendance

`shared_preferences` 2.5 : paquet officiel de l'équipe Flutter (flutter.dev), licence BSD-3,
toutes les plateformes visées (Android, iOS, macOS, Windows, Linux, web). Vérifié par
`osv-scanner` dans la CI de l'app. `shared_preferences_platform_interface` n'est qu'une
dépendance de test (préférences en mémoire).

## Conséquences

- Les réglages valent pour tous les comptes de l'appareil : changer de compte ne change pas
  la langue ni le thème. Ils ne relient aucune donnée à un compte et ne quittent pas
  l'appareil.
- Ils sont lisibles par qui accède au dossier de l'app (fichier non chiffré). Ce sont des
  choix d'affichage, pas des données d'écoute ; ils sont listés dans la cartographie RGPD.
- La déconnexion avec effacement des données (US-AUTH-05) ne les efface pas : ils ne
  dépendent d'aucun compte.
- Un réglage d'affichage futur suit la même voie ; une préférence propre à un compte reste
  dans son espace (ADR 0006).
