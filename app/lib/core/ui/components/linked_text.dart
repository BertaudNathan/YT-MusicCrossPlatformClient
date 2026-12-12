import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Adresses web (http, https) d'un texte : seules elles deviennent des
/// liens ; tout autre schéma reste du texte (securite.md).
final RegExp _webLink = RegExp(r'https?://[^\s<>"]+');

/// Ponctuation qui termine une phrase plutôt que l'adresse.
final RegExp _trailing = RegExp(r'[.,;:!?)\]}]+$');

/// Liens web trouvés dans [text], dans l'ordre.
List<Uri> webLinksIn(String text) => [
  for (final match in _webLink.allMatches(text)) ?_linkOf(match).uri,
];

({Uri? uri, int end}) _linkOf(RegExpMatch match) {
  final raw = match[0]!.replaceFirst(_trailing, '');
  final uri = Uri.tryParse(raw);
  final valid = uri != null && uri.host.isNotEmpty;
  return (uri: valid ? uri : null, end: match.start + raw.length);
}

/// Texte dont les adresses web sont des liens, ouverts par [onOpenLink] ;
/// annoncés comme liens par les lecteurs d'écran.
class LinkedText extends StatefulWidget {
  const new(
    this.text, {
    required this.onOpenLink,
    this.maxLines,
    this.style,
    super.key,
  });

  final String text;
  final ValueChanged<Uri> onOpenLink;

  /// `null` : tout le texte.
  final int? maxLines;
  final TextStyle? style;

  @override
  State<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends State<LinkedText> {
  final _recognizers = <TapGestureRecognizer>[];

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
    return Text.rich(
      TextSpan(children: _spans(Theme.of(context).colorScheme.primary)),
      style: widget.style,
      maxLines: widget.maxLines,
      overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
    );
  }

  List<InlineSpan> _spans(Color linkColor) {
    final text = widget.text;
    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in _webLink.allMatches(text)) {
      final (:uri, :end) = _linkOf(match);
      if (uri == null) continue;
      spans
        ..add(TextSpan(text: text.substring(start, match.start)))
        ..add(_link(text.substring(match.start, end), uri, linkColor));
      start = end;
    }
    return spans..add(TextSpan(text: text.substring(start)));
  }

  TextSpan _link(String text, Uri uri, Color color) {
    final recognizer = TapGestureRecognizer()
      ..onTap = () => widget.onOpenLink(uri);
    _recognizers.add(recognizer);
    // Souligné : un lien ne se distingue pas par la couleur seule.
    return TextSpan(
      text: text,
      recognizer: recognizer,
      mouseCursor: SystemMouseCursors.click,
      style: TextStyle(color: color, decoration: TextDecoration.underline),
    );
  }
}
