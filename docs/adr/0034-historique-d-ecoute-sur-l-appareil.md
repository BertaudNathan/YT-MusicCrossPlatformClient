# ADR 0034 — Historique d'écoute sur l'appareil

- Statut : accepté
- Date : 2026-12-28

## Contexte

Les statistiques et la rétrospective (US-STATS-03, 04 et 06) se calculent sur l'appareil, depuis
les écoutes faites dans l'app (US-STATS-02). [stats.md](../conventions/stats.md) fixe ce qu'est
une écoute et exige le temps « réellement audible » : pauses et sauts exclus, arrière-plan
compris. Le lecteur ne donne que des états et des positions, parfois espacées quand l'app est
en arrière-plan.

## Décision

- **Mesure** : entre deux positions reçues pendant la lecture, le temps entendu est la plus
  petite de deux durées, l'avance dans le titre et le temps passé (horloge monotone). Un saut
  avance sans que le temps passe ; une attente du réseau laisse passer le temps sans avancer ;
  en arrière-plan, les deux avancent ensemble. Aucun seuil à régler.
- **Une écoute** va du premier son d'un titre à son changement, à sa fin ou à la fermeture de
  la session. Un titre répété donne une écoute par passage ; un titre repris après une relance
  de l'app aussi. Moins d'une seconde : rien n'est enregistré.
- **Enregistrement** toutes les 10 secondes entendues, à la pause et à la fin, sous le même
  identifiant (UUID v4 aléatoire) : une app tuée perd 10 secondes au plus. Un échec
  d'écriture ne gêne jamais la lecture.
- **Déconnexion, changement de compte, session expirée** : la base de l'espace se ferme sans
  attendre l'écoute en cours, qui peut perdre elle aussi ses 10 dernières secondes. Accepté :
  l'attendre lierait la fermeture de l'espace aux statistiques. Jamais rien n'est écrit dans
  l'espace d'un autre compte.
- **Table `listening_events`** (version 15 de la base chiffrée de l'espace) : identifiant,
  titre (identifiant, nom), artistes (nom, page), heure locale de début et décalage avec UTC,
  temps entendu, et `qualified`. L'heure locale donne l'année civile de l'écoute par simple
  comparaison de texte.
- **`qualified`** est décidé à l'écoute : 30 secondes, ou le titre entier s'il est plus court (à
  une seconde près, les positions arrivant par à-coups). Il évite de garder la durée du titre.
- **Conservation** : année en cours et année précédente par défaut ; le reste est supprimé à
  l'ouverture de l'espace. Réglable par compte (US-PRIVACY-05) : 1, 2 ou 5 années civiles, celle
  en cours comprise, car les statistiques se lisent par année entière. Rien n'est supprimé
  tant que la durée choisie n'a pas pu être lue, ni si elle n'a pas pu être enregistrée.
- **Cloisonnement** : `features/stats/` est seul à lire la table ; le lecteur ne fait que
  lancer l'enregistrement. Un test d'architecture le vérifie. Sur le web, tout resterait en
  mémoire.

## Conséquences

- L'historique commence à cette version : rien n'est repris du passé.
- Rien n'est encore envoyé à YouTube (US-STATS-01) ni affiché (US-STATS-03).
- Depuis l'[ADR 0035](0035-accord-pour-l-historique-d-ecoute.md), rien n'est enregistré sans
  l'accord du compte.
