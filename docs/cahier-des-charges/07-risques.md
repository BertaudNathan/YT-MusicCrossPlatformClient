# 7. Risques et questions ouvertes

Probabilité et impact : **F** (faible), **M** (moyen), **E** (élevé).

## 7.1 Risques

| ID | Risque | Prob. | Impact | Parade |
|---|---|---|---|---|
| R1 | YouTube modifie ses API internes et casse ytmusicapi ou le décodage des flux | E | E | tests de contrat quotidiens (`contract.yml`) ; source isolée derrière des interfaces de repository ; mise à jour du serveur sans republier l'app ; message clair à l'utilisateur, jamais de plantage |
| R2 | **Lecture sur le web** : le navigateur ne peut pas appeler directement les serveurs de YouTube (CORS), donc la résolution des flux sur l'appareil n'y fonctionne pas | E | E | à trancher par un ADR avant la version 0.3 (voir Q1) |
| R3 | Publication sur les stores refusée (application tierce reposant sur une API non officielle, lecture en arrière-plan normalement réservée à YouTube Premium) | E | M | cadre pédagogique : distribution par builds signés (GitHub Releases) ; pas de publication sur les stores prévue |
| R4 | Google restreint ou révoque le client OAuth du projet (quota, validation de l'application) | M | E | client ID propre au projet, périmètres minimaux ; parcours de reconnexion testé ; procédure documentée de remplacement du client ID |
| R5 | `add_history_item` ne fait pas apparaître les écoutes dans le Recap officiel de YouTube | M | F | la rétrospective de l'app ne dépend que des données locales ; le Recap YouTube n'est jamais promis |
| R6 | Perte de la clé du coffre de statistiques | M | M | clé de récupération proposée à l'activation ; conséquence expliquée ; les statistiques locales restent intactes |
| R7 | Performances de la base chiffrée et du calcul des statistiques sur des appareils modestes | M | M | index et requêtes agrégées testées contre le calcul de référence ; calcul hors du fil d'interface ; mesure dans la recette |
| R8 | Portée du projet trop large pour l'équipe | E | M | MVP limité aux stories **M** ; stories **C** sacrifiables ; versions courtes et livrables |
| R9 | Écarts entre plateformes (audio en arrière-plan, téléchargements, stockage sécurisé sur le web) | M | M | builds des 6 plateformes en CI ; recette multi-plateformes avant chaque version ; limites du web affichées |

## 7.2 Questions ouvertes

| ID | Question | Options | À décider avant |
|---|---|---|---|
| Q1 | Comment lire l'audio sur le web (R2) ? | **a.** le serveur résout les flux et relaie l'audio pour le web uniquement (coût de bande passante, exposition aux CGU, l'IP du serveur porte toutes les lectures) ; **b.** web limité à la bibliothèque, aux statistiques et au pilotage d'un autre appareil (US-SYNC-02) ; **c.** retirer le web des plateformes de lecture | version 0.3 (ADR) |
| Q2 | Hébergement du serveur dans l'UE : quel fournisseur, quel budget ? | conteneur chez un hébergeur européen ; offre gratuite ou étudiante | version 0.2 |
| Q3 | Nom et identité visuelle de l'application | à proposer, sans reprise des marques YouTube et Spotify | version 1.0 |
| Q4 | Les cibles de performance BNF-02 à BNF-04 et les versions minimales de BNF-01 sont des propositions : sont-elles validées ? | valider ou ajuster après les premières mesures | version 0.3 |
