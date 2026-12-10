# Registre des traitements

Tenu au titre de l'article 30 du RGPD. Responsable : Nathan Bertaud, éditeur de l'app
(projet étudiant). Contact : issues du dépôt GitHub. Mis à jour par toute PR qui ajoute,
déplace ou envoie une donnée personnelle ([rgpd.md](../conventions/rgpd.md)).

Dernière mise à jour : 9 décembre 2026 (version 0.2).

| # | Traitement | Finalité | Base légale | Personnes | Données | Lieu | Destinataires | Conservation |
|---|---|---|---|---|---|---|---|---|
| T1 | Connexion au compte YouTube Music | accéder au compte de l'utilisateur | exécution du service demandé | utilisateurs de l'app | jetons OAuth Google (accès, rafraîchissement), date d'expiration | appareil, stockage sécurisé du système | Google (émetteur des jetons) | jusqu'à la déconnexion |
| T2 | Identification du compte connecté | afficher le compte connecté, demander la reconnexion au même compte | exécution du service demandé | utilisateurs de l'app | nom et identifiant de la chaîne YouTube | appareil, stockage sécurisé du système | aucun | jusqu'à la déconnexion |
| T3 | Relais de la connexion et des requêtes | obtenir, rafraîchir et révoquer les jetons sans exposer le secret OAuth du client | exécution du service demandé | utilisateurs de l'app | jetons en transit, jamais stockés | serveur du projet (UE, hébergeur à désigner) | Google | aucune (transit) |
| T6 | Recherche dans le catalogue | trouver titres, albums, artistes et playlists (US-SEARCH-01) | exécution du service demandé | utilisateurs de l'app | texte recherché, langue ; jeton vérifié auprès de Google sans être transmis à YouTube Music | serveur du projet (transit) | Google (`tokeninfo` : jeton seul ; YouTube Music : texte seul, sans compte, ADR 0010) | aucune (transit, jamais journalisé) |
| T5 | Espace local du compte | garder les données du compte sur l'appareil, invisibles des autres comptes | exécution du service demandé | utilisateurs de l'app | base chiffrée par compte : date de dernière ouverture, 10 dernières recherches (texte seul, sans date ; effaçables une à une ou toutes, US-SEARCH-01), sel de l'appareil, clé de l'espace | appareil : dossier privé de l'app (base chiffrée), stockage sécurisé (sel, clé) | aucun | conservé à la déconnexion ; supprimé à la déconnexion si l'utilisateur le demande (US-AUTH-05) ; liste des espaces et purge après la durée de conservation à venir (US-PRIVACY-07) |
| T4 | Journaux techniques du serveur | sécurité et diagnostic | intérêt légitime | utilisateurs de l'app | adresse IP tronquée, route, code de réponse, horodatage ; ni jeton ni identifiant de compte | serveur du projet | aucun | 30 jours |

**Points ouverts avant le premier déploiement public**

- T3 et T4 : désigner l'hébergeur (UE) et compléter les mentions légales de l'app
  (`legalNoticeHostingBody` dans les fichiers ARB).
- T4 : la troncature de l'IP et la purge à 30 jours ne sont pas encore implémentées côté
  serveur (journaux d'accès par défaut d'uvicorn) ; elles doivent l'être avant tout
  déploiement public.
