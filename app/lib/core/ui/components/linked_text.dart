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
/// annoncés comme liens par les lecteurs d'écran. Au clavier, Tab va de l'un à
/// l'autre, Entrée ouvre celui qui est en surbrillance.
class LinkedText extends StatefulWidget {
  const new(
    this.text, {
    required this.onOpenLink,
    this.onLinkFocused,
    this.maxLines,
    this.style,
    super.key,
  });

  final String text;
  final ValueChanged<Uri> onOpenLink;

  /// Un lien prend le focus : il doit être visible.
  final VoidCallback? onLinkFocused;

  /// `null` : tout le texte.
  final int? maxLines;
  final TextStyle? style;

  @override
  State<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends State<LinkedText> {
  final _recognizers = <TapGestureRecognizer>[];

  /// Rang du lien qui a le focus.
  int? _focused;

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
    final text = Text.rich(
      TextSpan(children: _spans(Theme.of(context).colorScheme)),
      style: widget.style,
      maxLines: widget.maxLines,
      overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
    );
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: webLinksIn(widget.text).indexed.fold(text, _reachable),
    );
  }

  /// [text] où Tab s'arrête aussi sur [link] : un morceau de texte ne peut
  /// pas prendre le focus lui-même.
  Widget _reachable(Widget text, (int, Uri) link) {
    final (index, uri) = link;
    return FocusTraversalOrder(
      order: NumericFocusOrder(index.toDouble()),
      child: FocusableActionDetector(
        includeFocusSemantics: false,
        onFocusChange: (focused) => _onFocus(index, focused: focused),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onOpenLink(uri),
          ),
        },
        child: text,
      ),
    );
  }

  void _onFocus(int index, {required bool focused}) {
    setState(() {
      if (focused) {
        _focused = index;
      } else if (_focused == index) {
        _focused = null;
      }
    });
    if (focused) widget.onLinkFocused?.call();
  }

  List<InlineSpan> _spans(ColorScheme colors) {
    final text = widget.text;
    final spans = <InlineSpan>[];
    var start = 0;
    var index = 0;
    for (final match in _webLink.allMatches(text)) {
      final (:uri, :end) = _linkOf(match);
      if (uri == null) continue;
      spans
        ..add(TextSpan(text: text.substring(start, match.start)))
        ..add(
          _link(
            text.substring(match.start, end),
            uri,
            _linkStyle(colors, focused: index++ == _focused),
          ),
        );
      start = end;
    }
    return spans..add(TextSpan(text: text.substring(start)));
  }

  TextSpan _link(String text, Uri uri, TextStyle style) {
    final recognizer = TapGestureRecognizer()
      ..onTap = () => widget.onOpenLink(uri);
    _recognizers.add(recognizer);
    return TextSpan(
      text: text,
      recognizer: recognizer,
      mouseCursor: SystemMouseCursors.click,
      style: style,
    );
  }

  /// Souligné : un lien ne se distingue pas par la couleur seule.
  static TextStyle _linkStyle(ColorScheme colors, {required bool focused}) =>
      TextStyle(
        color: focused ? colors.onPrimary : colors.primary,
        backgroundColor: focused ? colors.primary : null,
        decoration: TextDecoration.underline,
      );
}
