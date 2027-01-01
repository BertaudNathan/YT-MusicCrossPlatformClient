import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/side_navigation.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Page d'une liste de titres : sur un écran large, l'en-tête (pochette,
/// titre, actions) reste dans une colonne à gauche et la liste défile à
/// droite ; sinon, la liste prend toute la place, l'en-tête en premier.
class SplitPage extends StatefulWidget {
  const new({required this.header, required this.list, super.key});

  final Widget header;

  /// Liste, à construire avec l'en-tête reçu en première ligne ; `null` : il
  /// est déjà affiché à côté.
  final Widget Function(Widget? header) list;

  /// Vrai sous une [SplitPage] en deux colonnes : l'en-tête y prend ses aises.
  static bool isSplit(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Split>() != null;

  @override
  State<SplitPage> createState() => _SplitPageState();
}

class _SplitPageState extends State<SplitPage> {
  // La liste garde son état (modifications en cours) quand la fenêtre change
  // de largeur.
  final GlobalKey<State<StatefulWidget>> _list = GlobalKey();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        constraints.maxWidth >= _minWidth(context)
        ? _columns()
        : _readable(
            AppSizes.maxReadingWidth,
            widget.list(widget.header),
            Alignment.topCenter,
          ),
  );

  // À côté de la barre latérale, une tablette a moins de place mais un écran
  // couché : deux colonnes l'occupent mieux.
  static double _minWidth(BuildContext context) => hasSideNavigation(context)
      ? AppSizes.maxReadingWidth
      : AppSizes.expandedWidth;

  Widget _columns() => _Split(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: AppSizes.headerColumnWidth,
          child: SingleChildScrollView(
            primary: false,
            padding: const EdgeInsetsDirectional.all(AppSizes.spaceSm),
            child: widget.header,
          ),
        ),
        Expanded(
          child: _readable(
            AppSizes.maxListWidth,
            widget.list(null),
            AlignmentDirectional.topStart,
          ),
        ),
      ],
    ),
  );

  Widget _readable(double width, Widget list, AlignmentGeometry alignment) =>
      Align(
        alignment: alignment,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: KeyedSubtree(key: _list, child: list),
        ),
      );
}

class _Split extends InheritedWidget {
  const new({required super.child});

  @override
  bool updateShouldNotify(_Split oldWidget) => false;
}
