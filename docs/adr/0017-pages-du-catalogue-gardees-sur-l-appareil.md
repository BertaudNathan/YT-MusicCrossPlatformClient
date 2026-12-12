# ADR 0017 — Pages album et artiste gardées sur l'appareil

- Statut : accepté
- Date : 2026-12-12

## Contexte

Les pages album et artiste (US-LIBRARY-05) étaient redemandées au serveur à chaque ouverture :
attente à chaque retour sur une page déjà vue, et page vide hors connexion, contre la règle
offline-first. Leur contenu (catalogue public) change rarement.

## Décision

- Les **10 dernières pages ouvertes**, tous genres confondus (album, artiste, et playlist
  quand elle existera), sont gardées dans la **base chiffrée de l'espace du compte**
  (ADR 0006), table `kept_catalog_pages` (schéma 4) : genre, identifiant, langue, corps de la
  page, heure d'obtention et heure d'ouverture. Ouvrir une 11ᵉ page oublie la moins
  récemment ouverte.
- Elles sont gardées **au format du contrat d'API**, telles que reçues, et relues par le même
  mapper que les réponses du serveur : une ligne altérée est ignorée.
- Une page gardée s'affiche **tout de suite**. Moins d'une heure après son obtention, elle
  n'est pas redemandée. Passé une heure, elle est redemandée en arrière-plan ; la nouvelle
  n'est affichée et gardée à sa place **que si son contenu a changé** (comparaison du corps
  reçu). Sans réseau, la page gardée reste affichée, sans message d'erreur.
- Le port `KeptCatalogPages` a une implémentation en mémoire pour le web, sans espace local.

## Conséquences

- Une page déjà vue se rouvre instantanément, et sans réseau, app relancée comprise.
- Une page peut rester affichée jusqu'à une heure après un changement côté YouTube Music.
- La liste des 10 dernières pages ouvertes est une donnée personnelle (navigation) : chiffrée,
  invisible des autres comptes, supprimée avec l'espace ; le registre et la cartographie RGPD
  le notent.
