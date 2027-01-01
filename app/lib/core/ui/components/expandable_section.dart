import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/components/tile_columns.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Section titrée qui n'affiche que ses [folded] premiers éléments, puis
/// « Tout afficher » ; rien quand elle est vide.
class ExpandableSection extends StatefulWidget {
  const new({
    required this.title,
    required this.children,
    this.folded = 4,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final int folded;

  @override
  State<ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<ExpandableSection> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.children;
    if (items.isEmpty) return const SizedBox.shrink();
    final foldable = items.length > widget.folded;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(widget.title),
        TileColumns(
          children: [
            ...(_expanded || !foldable) ? items : items.take(widget.folded),
          ],
        ),
        if (foldable)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSizes.spaceSm,
            ),
            child: TextButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(
                _expanded ? l10n.catalogShowLess : l10n.catalogShowMore,
              ),
            ),
          ),
      ],
    );
  }
}
