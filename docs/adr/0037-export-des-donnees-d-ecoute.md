# ADR 0037 — Export des données d'écoute

- Statut : accepté
- Date : 2026-12-30

## Contexte

US-PRIVACY-03 : l'utilisateur emporte son historique et ses statistiques en JSON et CSV (droits
d'accès et de portabilité, [rgpd.md](../conventions/rgpd.md)). Ces données ne quittent l'appareil
que sur sa décision, et l'app doit écrire un fichier hors de son propre dossier sur cinq
plateformes.

## Décision

- **Trois fichiers au choix** : JSON (tout, sans perte), CSV de l'historique, CSV des
  statistiques. Un seul CSV mêlerait deux tableaux différents.
- **Format stable** : noms de champs en anglais, quelle que soit la langue ; le JSON porte un
  numéro de version. Les statistiques exportées viennent du même calcul que celles affichées.
- **CSV pour tableurs** : UTF-8 avec marque d'encodage, séparateur « ; » dans les régions où la
  virgule sert aux décimales, d'après l'appareil et non la langue de l'app. Un titre vient de
  YouTube et ne doit pas être exécuté comme une formule : une apostrophe précède tout `=`, `+`,
  `-` ou `@` au début du texte ou après une virgule, un point-virgule, une tabulation ou un
  retour à la ligne, car un tableur qui attend un autre séparateur coupe dans le texte. Le JSON
  garde le titre exact.
- **Fichier non chiffré**, sinon aucun autre logiciel ne le lirait : l'utilisateur en est
  prévenu avant de choisir.
- **`file_picker`** ouvre la fenêtre d'enregistrement du système. Aucune permission de stockage.
  `FilePickerSaver` est le seul code qui l'importe.

### Dépendance

`file_picker` 13.6.3 : éditeur vérifié, 150/160 points pub, publié ce mois-ci, licence MIT. Lui et
ses paquets de plateforme n'ont aucune faille connue dans la base OSV au 2026-12-30.
`file_selector` (flutter.dev), déjà présent par `image_picker`, n'enregistre pas sur mobile.

Vérifié dans son code : Android écrit directement dans le document choisi ; iOS passe par un
fichier temporaire, supprimé à la fin de la demande ; les autres écrivent à l'emplacement choisi.
Sur Windows et Linux, la fenêtre bloque l'app : on ne change pas de compte pendant qu'elle est
ouverte.

### Configuration des plateformes

- macOS : droit `com.apple.security.files.user-selected.read-write` (bac à sable), à la place de
  la lecture seule.
- Android, iOS, Windows, Linux : rien à déclarer.

## Conséquences

- Une fois enregistré, le fichier échappe à l'app : ni la purge ni la suppression de
  l'historique ne l'atteignent.
- Si le système ferme l'app pendant que la fenêtre d'enregistrement est ouverte, l'export est à
  refaire : Android laisse un fichier vide à l'endroit choisi, iOS une copie dans le dossier
  temporaire de l'app, inaccessible aux autres apps, jusqu'à ce que le système le vide.
- Rien sur le web, où aucun historique n'est enregistré.
- Un champ retiré ou changé de sens dans le JSON demande un nouveau numéro de version.
