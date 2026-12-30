import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/linked_text.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Texte à liens limité à [folded] lignes, puis « Lire la suite » quand il
/// les dépasse.
class FoldableText extends StatefulWidget {
  const new(this.text, {required this.onOpenLink, this.folded = 4, super.key});

  final String text;
  final ValueChanged<Uri> onOpenLink;
  final int folded;

  @override
  State<FoldableText> createState() => _FoldableTextState();
}

class _FoldableTextState extends State<FoldableText> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style = DefaultTextStyle.of(context).style;
      final foldable = _overflows(context, style, constraints.maxWidth);
      final l10n = context.l10n;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinkedText(
            widget.text,
            onOpenLink: widget.onOpenLink,
            // Le lien est peut-être dans la partie repliée.
            onLinkFocused: () => setState(() => _expanded = true),
            maxLines: _expanded ? null : widget.folded,
          ),
          if (foldable)
            TextButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(
                _expanded ? l10n.catalogReadLess : l10n.catalogReadMore,
              ),
            ),
        ],
      );
    },
  );

  bool _overflows(BuildContext context, TextStyle style, double width) {
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: style),
      maxLines: widget.folded,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final exceeds = painter.didExceedMaxLines;
    painter.dispose();
    return exceeds;
  }
}
