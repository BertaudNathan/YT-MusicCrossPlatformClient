# Audit d'accessibilité avant la 1.0

Date : 30 décembre 2026. Version auditée : commit 5be9095 (`feature/app-other-sessions`), soit
la 0.6.0 et les stories de vie privée de la 1.0. Référentiels : WCAG 2.2 niveau AA et RGAA 4.1.

## 1. Résultat

L'audit a confirmé dix défauts : quatre majeurs, six mineurs. **Ils sont corrigés** depuis, chacun
avec un test ([§4](#4-corrections)). L'app reste **déclarée non conforme** : la vérification est
partielle.

Cet audit ne donne **pas de taux de conformité RGAA** : les 106 critères n'ont pas été évalués
un par un, et aucun lecteur d'écran n'a été utilisé ([§6](#6-ce-qui-reste-à-vérifier-par-une-personne)).

## 2. Périmètre et méthode

| Moyen | Ce qui a été contrôlé |
|---|---|
| Lecture du code | noms accessibles, titres, annonces, gestes, images, animations, formulaires : composants partagés et pages principales |
| Tests des pages rejoués | texte à 200 % sur un écran de 360 × 640, avec la police Roboto |
| Mesures sur le rendu | visibilité du focus de 12 commandes, couleurs du curseur de lecture, dans les 4 thèmes |
| Mesures au clavier | défilement des pages légales et liens d'une biographie (Windows, macOS, Android simulés) |
| App web dans un navigateur | accueil, connexion sans serveur, pages légales : langue, titre, arbre d'accessibilité, clavier, largeur 320 px |

Les pages qui demandent un compte n'ont pas été ouvertes dans l'app réelle : elles sont
contrôlées par le code et par les tests seulement.

## 3. Défauts confirmés

Cette partie décrit l'app telle qu'elle était au moment de l'audit.

### Majeurs

Une personne concernée perd une information ou ne peut pas aller au bout.

#### A1 — Les fenêtres de confirmation coupent leur texte agrandi

WCAG 1.4.4, RGAA 10.4. `app/lib/core/ui/components/confirm_dialog.dart`

Le contenu ne défile pas. Le message de suppression d'une autre session, mesuré en français :

| Écran | Texte | Hauteur visible | Hauteur nécessaire |
|---|---|---|---|
| 320 × 568 | 130 % | 177 | 286 |
| 360 × 640 | 130 % | 234 | 234 |
| 360 × 640 | 150 % | 272 | 330 |
| 360 × 640 | 200 % | 168 | 480 |
| 640 × 360 (couché) | 200 % | 64 | 240 |

Le texte est coupé sans signe visible, alors qu'il annonce une suppression définitive. Les
fenêtres avec une case à cocher (déconnexion, arrêt de l'historique) débordent aussi : la case
« supprimer aussi les données » peut être hors d'atteinte.

Correction : rendre le contenu défilant et tester à 200 % sur petit écran.

#### A2 — Le focus clavier se voit mal, parfois pas du tout

WCAG 2.4.7 et 1.4.11, RGAA 10.7. `app/lib/core/ui/theme/app_theme.dart`

| Commande | Contraste maximal entre avec et sans focus, selon le thème |
|---|---|
| Bouton teinté, puce choisie, interrupteur allumé | **1,00 : aucun changement** |
| Bouton plein, bouton texte, bouton icône | 1,16 à 1,24 |
| Ligne de liste, puce non choisie, zone cliquable | 1,27 à 1,46 |
| Interrupteur éteint | 1,38 à 2,82 |
| Bouton contour | 2,04 à 2,99 |
| Curseur de lecture | 7,54 à 21,00 (conforme) |

Le seuil visé est 3:1. Le contraste élevé n'y change rien. Cause probable des trois
premiers : le thème ne définit pas les couleurs « container », qui retombent sur la couleur
principale, comme la teinte de focus.

Correction : un contour de focus commun, d'au moins 2 dp et 3:1, dans le thème.

#### A3 — Certains contenus ne défilent pas au clavier sur ordinateur

WCAG 2.1.1, RGAA 12.8 et 7.3. `app/lib/features/legal/presentation/legal_page.dart`

Sur les pages légales, Page suivante, flèches et espace ne font rien : 0 pixel sur 2 996, sur
Windows et macOS simulés, et constaté dans le navigateur. Au clavier, on ne lit que le premier
écran, y compris de la déclaration d'accessibilité. Android n'est pas touché. Les listes de
titres défilent quand le focus avance ; les cartes hautes de la rétrospective sont à vérifier.

Correction : relier le défilement de la page au clavier sur toutes les plateformes.

#### A4 — Sur le web, le lecteur d'écran ne trouve rien au premier abord

WCAG 4.1.2, RGAA 7.1. `app/lib/main.dart`

L'arbre d'accessibilité est vide jusqu'à ce que la personne active un bouton invisible,
« Enable accessibility », en anglais même dans l'app en français. Notre règle demande
`ensureSemantics()` sur le web : l'appel manque. Une fois l'arbre activé, l'accueil et les pages
légales exposent bien leurs titres et leurs boutons.

Correction : l'appeler au démarrage sur le web.

### Mineurs

Un autre moyen existe, ou l'effet est limité.

| N° | Défaut | Critère | Où | Correction |
|---|---|---|---|---|
| A5 | Les liens d'une biographie d'artiste s'ouvrent au toucher, jamais au clavier | WCAG 2.1.1 | `linked_text.dart` | Rendre chaque lien atteignable |
| A6 | Le cadrage d'une image de playlist ne se déplace qu'en glissant ; seul le zoom a des boutons | WCAG 2.1.1 et 2.5.7 | `playlist_image_crop.dart` | Boutons de déplacement ou flèches |
| A7 | La partie non lue du curseur se confond avec le fond : 1,00 sur la page, 1,11 à 1,14 dans le mini-lecteur | WCAG 1.4.11 | `app_theme.dart` | Couleur de piste à 3:1 |
| A8 | Le titre du navigateur est « YT Music Client » sur toutes les pages essayées | WCAG 2.4.2, RGAA 8.6 | `app.dart` | Un titre par page |
| A9 | L'app web installée demande l'orientation portrait | WCAG 1.3.4, RGAA 13.9 | `web/manifest.json` | Accepter toute orientation |
| A10 | Sur le web, tous les titres essayés sont de niveau 2, sans niveau 1 | WCAG 1.3.1, RGAA 9.1 | `Semantics(header: true)` | Donner un niveau aux titres |

A6 est classé mineur parce que l'image centrée reste utilisable sans la déplacer.

### À améliorer, sans défaut de conformité établi

- Le nom affiché par Android, Windows et Linux est « ytmusic_client », au lieu de
  « YT Music Client ». Sur le web, c'est corrigé.
- Le titre d'une page peut être coupé dans la barre du haut (« Politique de confident… » à
  320 px).
- `accessibilite.md` demande `lang` sur le web : Flutter le posait au démarrage, `index.html` ne
  le contenait pas. C'est corrigé.

## 4. Corrections

| N° | Correction | Vérifiée par |
|---|---|---|
| A1 | Titre et contenu des fenêtres défilent ; les boutons restent en vue | test à 200 % sur 360 × 640 |
| A2 | `FocusRing` entoure tout élément focalisé d'un contour à deux tons, dès que le clavier sert | tests et navigateur |
| A3 | Pages légales, statistiques et rétrospective reliées au clavier | tests Windows, macOS, Linux ; navigateur (pages légales) |
| A4 | Arbre d'accessibilité ouvert au démarrage sur le web | test et navigateur |
| A5 | Tab va d'un lien à l'autre, Entrée ouvre celui en surbrillance | tests |
| A6 | Quatre boutons déplacent l'image | tests |
| A7 | Couleur de piste dédiée, au moins 3:1 sur la page et le mini-lecteur | tests sur les 4 palettes |
| A8 | Chaque page a son titre d'onglet | tests et navigateur |
| A9 | L'app web installée suit l'orientation de l'appareil | test du manifeste |
| A10 | `AppHeading` : niveau 1 pour la page, 2 pour ses parties | tests et navigateur |

Limites connues :

- L'onglet dit « Album », « Artiste » ou « Playlist », sans le nom de l'élément ouvert.
- Le lecteur plein écran n'a pas de titre de niveau 1.
- Un champ de texte garde sa propre marque de focus : bordure plus épaisse et curseur.

## 5. Points conformes constatés

- **Langue de la page** : `lang` vaut « fr », puis « en » quand la langue choisie change.
- **Texte à 200 %** : aucun débordement dans les tests rejoués, hors fenêtres de A1.
- **Largeur 320 px** : accueil et politique de confidentialité sans défilement horizontal.
- **Curseur de lecture** : lu « 1:05 sur 5:38 », réglable au clavier et au lecteur d'écran.
- **Gestes** : chaque balayage du lecteur double un bouton ; la file se réordonne par un menu.
- **Couleur seule** : aléatoire, répétition et choix ont une icône ou une coche, et un état lu.
- **Mouvement** : rien n'avance tout seul ; les animations suivent le réglage du système.
- **Formulaire de playlist** : le premier champ refusé reçoit le focus, avec son message.
- **Tests des pages** : cibles de 48 dp, noms et contraste du texte déjà vérifiés.

## 6. Ce qui reste à vérifier par une personne

Aucun outil ne remplace ces essais. Ils n'ont pas été faits.

| Essai | Pourquoi |
|---|---|
| TalkBack (Android) : se connecter, chercher, lire, gérer la file, modifier une playlist | Flutter déclare que les annonces directes ne sont pas prises en charge sur Android ; l'app en envoie à six endroits (titre qui commence, nombre de résultats, connexion perdue…) |
| VoiceOver (iOS et macOS) : mêmes parcours | Ordre de lecture et actions des lignes |
| NVDA (Windows et web) : mêmes parcours | Arbre d'accessibilité de Windows et du web |
| Clavier seul sur Windows : tous les parcours | Ordre du focus, retour du focus après une fenêtre |
| Texte du système au maximum sur un vrai téléphone | Pages réelles, avec de vraies données |

## 7. Suite proposée

1. Faire les essais du §6 pendant la recette complète.
2. Évaluer les critères du RGAA un par un, pour donner un taux de conformité.
3. Mettre à jour la déclaration publique avec ces résultats.
