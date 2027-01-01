import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Lignes côte à côte, autant de colonnes que la largeur en permet : une seule
/// sur un téléphone. Lues ligne par ligne, de gauche à droite.
class TileColumns extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = _columnsIn(constraints.maxWidth);
      return Column(
        children: [
          for (var i = 0; i < _rows(children.length, columns); i++)
            _row(i, columns, children.length, (index) => children[index]),
        ],
      );
    },
  );
}

/// Liste qui défile de lignes côte à côte (voir [TileColumns]), construites à
/// mesure ; une seule colonne garde une largeur lisible.
class TileColumnsList extends StatelessWidget {
  const new({
    required this.itemCount,
    required this.itemBuilder,
    this.maxColumns = 3,
    super.key,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final int maxColumns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = _columnsIn(constraints.maxWidth).clamp(1, maxColumns);
      final list = ListView.builder(
        itemCount: _rows(itemCount, columns),
        itemBuilder: (context, row) => _row(
          row,
          columns,
          itemCount,
          (index) => itemBuilder(context, index),
        ),
      );
      if (columns > 1) return list;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
          child: list,
        ),
      );
    },
  );
}

int _columnsIn(double width) =>
    (width / AppSizes.tileColumnWidth).floor().clamp(1, 3);

int _rows(int count, int columns) => (count / columns).ceil();

Widget _row(int row, int columns, int count, Widget Function(int) tile) {
  final first = row * columns;
  if (columns == 1) return tile(first);
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = first; i < first + columns; i++)
        Expanded(child: i < count ? tile(i) : const SizedBox.shrink()),
    ],
  );
}
