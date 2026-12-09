# Registre des traitements

Tenu au titre de l'article 30 du RGPD. Responsable : Nathan Bertaud, éditeur de l'app
(projet étudiant). Contact : issues du dépôt GitHub. Mis à jour par toute PR qui ajoute,
déplace ou envoie une donnée personnelle ([rgpd.md](../conventions/rgpd.md)).

Dernière mise à jour : 9 décembre 2026 (version 0.2).

| # | Traitement | Finalité | Base légale | Personnes | Données | Lieu | Destinataires | Conservation |
|---|---|---|---|---|---|---|---|---|
| T1 | Connexion au compte YouTube Music | accéder au compte de l'utilisateur | exécution du service demandé | utilisateurs de l'app | jetons OAuth Google (accès, rafraîchissement), date d'expiration | appareil, stockage sécurisé du système | Google (émetteur des jetons) | jusqu'à la déconnexion |
| T2 | Identification du compte connecté | afficher le compte connecté, demander la reconnexion au même compte | exécution du service demandé | utilisateurs de l'app | nom et identifiant de la chaîne YouTube | appareil, stockage sécurisé du système | aucun | jusqu'à la déconnexion |
| T3 | Relais de la connexion et des requêtes | obtenir et rafraîchir les jetons sans exposer le secret OAuth du client | exécution du service demandé | utilisateurs de l'app | jetons en transit, jamais stockés | serveur du projet (UE, hébergeur à désigner) | Google | aucune (transit) |
| T4 | Journaux techniques du serveur | sécurité et diagnostic | intérêt légitime | utilisateurs de l'app | adresse IP tronquée (/24 en IPv4, /48 en IPv6), méthode, gabarit de route, code de réponse, horodatage UTC ; ni en-tête, ni jeton, ni query string, ni identifiant de compte | serveur du projet, fichier `logs/access.log` tourné chaque jour ([ADR 0005](../adr/0005-journal-acces-serveur-conforme-rgpd.md)) | aucun | 30 jours, purge automatique |

**Points ouverts avant le premier déploiement public**

- T3 et T4 : désigner l'hébergeur (UE) et compléter les mentions légales de l'app
  (`legalNoticeHostingBody` dans les fichiers ARB).
- T4 : derrière un proxy inverse, activer `--proxy-headers` (avec la liste des proxys de
  confiance) pour journaliser l'IP tronquée du client et non celle du proxy.
- T1 et T2 : la déconnexion (US-AUTH-05) efface ces données ; à vérifier par REC-AUTH quand
  elle sera livrée.
