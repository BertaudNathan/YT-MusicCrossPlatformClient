import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Nom d'une ligne de crédits ; [onOpen] en fait un lien vers sa page.
@immutable
final class CreditLink {
  const new(this.text, {this.onOpen, this.openLabel});

  final String text;

  /// `null` : simple texte.
  final VoidCallback? onOpen;

  /// Action proposée aux lecteurs d'écran (« Voir l'album »).
  final String? openLabel;
}

/// Ligne de crédits (artistes, album…) dont les noms ouvrent leur page.
///
/// Les noms d'un groupe sont séparés par des virgules, les groupes par le
/// séparateur traduit. Lue comme un texte simple : les liens, trop petits
/// pour des cibles tactiles (liens en ligne, WCAG 2.5.8), sont offerts par
/// le conteneur en menu ou en actions du lecteur d'écran
/// ([creditSemanticsActions]).
class CreditsText extends StatefulWidget {
  const new(
    this.groups, {
    this.style,
    this.maxLines = 1,
    this.textAlign = TextAlign.start,
    super.key,
  });

  final List<List<CreditLink>> groups;
  final TextStyle? style;
  final int maxLines;
  final TextAlign textAlign;

  @override
  State<CreditsText> createState() => _CreditsTextState();
}

class _CreditsTextState extends State<CreditsText> {
  final _recognizers = <TapGestureRecognizer>[];
  CreditLink? _hovered;

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final separator = context.l10n.searchDetailsSeparator;
    return Text.rich(
      TextSpan(children: _spans(separator)),
      semanticsLabel: creditsPlainText(widget.groups, separator),
      style: widget.style,
      maxLines: widget.maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: widget.textAlign,
    );
  }

  List<InlineSpan> _spans(String separator) => [
    for (final (g, group)
        in widget.groups.where((g) => g.isNotEmpty).indexed) ...[
      if (g > 0) TextSpan(text: separator),
      for (final (i, link) in group.indexed) ...[
        if (i > 0) const TextSpan(text: ', '),
        _span(link),
      ],
    ],
  ];

  TextSpan _span(CreditLink link) {
    final open = link.onOpen;
    if (open == null) return TextSpan(text: link.text);
    final recognizer = TapGestureRecognizer()..onTap = open;
    _recognizers.add(recognizer);
    return TextSpan(
      text: link.text,
      recognizer: recognizer,
      mouseCursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = link),
      onExit: (_) => setState(() => _hovered = null),
      style: identical(_hovered, link)
          ? const TextStyle(decoration: TextDecoration.underline)
          : null,
    );
  }
}

/// Texte des crédits sans liens : libellés et annonces.
String creditsPlainText(List<List<CreditLink>> groups, String separator) => [
  for (final group in groups)
    if (group.isNotEmpty) [for (final link in group) link.text].join(', '),
].join(separator);

/// Liens des crédits, en actions du lecteur d'écran.
Map<CustomSemanticsAction, VoidCallback> creditSemanticsActions(
  List<List<CreditLink>> groups,
) => {
  for (final group in groups)
    for (final link in group)
      if ((link.onOpen, link.openLabel) case (final open?, final label?))
        CustomSemanticsAction(label: label): open,
};
