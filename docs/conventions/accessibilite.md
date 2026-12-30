# Ergonomie et accessibilité (RGAA 4.1 / WCAG 2.2 AA)

**Design system** (`app/lib/core/ui/`) : toutes les couleurs, tailles, espacements et durées
viennent des tokens. Aucune valeur en dur (`Color(0x...)`, `EdgeInsets.all(13)`) hors tokens.
Chaque paire couleur texte/fond des tokens est vérifiée par un test unitaire de contraste.

Exigences :

- Contraste ≥ 4.5:1 texte normal, ≥ 3:1 gros texte (≥ 18.66 px gras / 24 px) et icônes/bordures
  de composants. Thèmes clair **et** sombre conformes, + mode contraste élevé.
- Cibles tactiles ≥ **48×48 dp** (y compris boutons icône du lecteur).
- `Semantics` / `tooltip` / `semanticLabel` sur tout élément interactif ou image porteuse de sens ;
  images décoratives exclues (`excludeSemantics`).
- Texte redimensionnable jusqu'à 200 % sans perte d'information ni débordement.
- Navigation complète au clavier sur desktop/web (ordre de focus logique, focus visible,
  raccourcis du lecteur dans `PlayerShortcuts` : espace = lecture/pause, ← / → = seek,
  Ctrl/Cmd + ← / → = titre précédent/suivant ; ↑ / ↓ = volume quand l'app le réglera) ;
  aucun piège au clavier. Un raccourci ne prend jamais une touche à un champ de texte ni
  l'espace au bouton qui a le focus.
- Gestes tactiles (balayage) : par `SwipeArea`, ou par un `PageView` limité à
  `SwipeArea.devices` quand l'élément voisin doit suivre le doigt ; au doigt ou au stylet seulement,
  jamais seule façon d'agir : un bouton fait la même chose (WCAG 2.5.1). Le geste n'est pas
  exposé au lecteur d'écran, qui passe par ce bouton.
- Respect de `MediaQuery.disableAnimations` (réduction des animations).
- L'information n'est jamais portée par la couleur seule.
- Annonces lecteur d'écran (`SemanticsService.announce`) pour les changements d'état
  (piste suivante, ajout à la playlist, erreurs).
- Focus clavier : `FocusRing`, autour de toute l'app, entoure l'élément qui a le focus. Ne pas
  s'en remettre à la teinte de Material (contraste sous 3:1).
- Titres : `PageHeading` dans la barre du haut (niveau 1), `AppHeading` ailleurs (niveau 2).
  Jamais `Semantics(header: true)` directement ; un test le refuse.
- Page faite surtout de texte : `primary: true` sur sa zone qui défile, sinon le clavier ne la
  fait pas défiler sur ordinateur.
- Fenêtre (`AlertDialog`) : `scrollable: true`, sinon un texte agrandi est coupé sans signe.
- Route nouvelle : son nom dans `pageNameOf` (`core/routing/document_title.dart`).
- Web : sémantique activée (`SemanticsBinding.instance.ensureSemantics()`), `lang` défini.

Test obligatoire pour chaque page :

```dart
final handle = tester.ensureSemantics();
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
await expectLater(tester, meetsGuideline(textContrastGuideline));
handle.dispose();
```

**Audits** : [audit avant la 1.0](../accessibilite/audit-1.0.md) (30 décembre 2026 : dix défauts, corrigés ; essais au lecteur d'écran à faire).
