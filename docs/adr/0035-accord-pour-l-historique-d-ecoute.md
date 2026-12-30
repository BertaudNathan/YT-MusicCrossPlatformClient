# ADR 0035 — Accord demandé pour l'historique d'écoute

- Statut : accepté
- Date : 2026-12-29

## Contexte

L'app enregistre les écoutes sur l'appareil ([ADR 0034](0034-historique-d-ecoute-sur-l-appareil.md)).
L'utilisateur doit savoir ce qui est gardé et où (US-PRIVACY-01) et pouvoir le refuser
(US-PRIVACY-02). [stats.md](../conventions/stats.md) prévoyait un enregistrement actif par
défaut, avec une simple information à l'onboarding, et un second réglage pour l'historique
YouTube.

## Décision

- **Rien n'est enregistré sans réponse.** À la première ouverture de son espace, chaque compte
  voit une page qui dit ce qui est gardé sur l'appareil, puis demande s'il veut un historique
  d'écoute. Deux boutons de même importance : refuser est aussi simple qu'accepter.
- La page se pose par-dessus celle qui était demandée, qui s'affiche après la réponse. Ce
  n'est pas une route : un lien profond ne peut pas la contourner. La politique de
  confidentialité s'ouvre depuis elle.
- **Un choix par compte**, dans les réglages de son espace chiffré (`listening_history`) :
  il disparaît avec l'espace, et un compte ne répond jamais pour un autre. Un choix illisible
  n'autorise rien.
- **Réglage** « Enregistrer mon historique d'écoute dans l'app ». L'arrêt est immédiat, après une
  confirmation qui propose de supprimer aussi ce qui est enregistré (décoché par défaut).
  Une autre action supprime l'historique gardé, que l'enregistrement soit actif ou arrêté, sans
  toucher au réglage (US-PRIVACY-04). L'écoute en cours est comptée jusqu'à l'arrêt, ou supprimée avec le reste.
- La suppression des années trop anciennes continue même après un refus.
- **Pas de réglage « Partager avec YouTube »** : aucune voie officielle n'écrit dans cet
  historique ([ADR 0018](0018-bibliotheque-par-l-api-youtube-data.md)). Un réglage sans effet
  tromperait. Il viendra avec US-STATS-01, si elle devient possible.

## Conséquences

- Écart assumé avec « activé par défaut » : stats.md est mis à jour.
- Le web ne lit aucun titre : ni page, ni réglage, ni historique.
- Une réponse qui n'a pas pu être enregistrée vaut jusqu'à la fermeture de l'app ou à la
  déconnexion ;
  l'utilisateur en est averti.
