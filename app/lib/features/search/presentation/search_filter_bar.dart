import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/presentation/search_result_details.dart';

/// Choix du genre de résultats ; le filtre choisi est annoncé « sélectionné ».
class SearchFilterBar extends StatelessWidget {
  const new({required this.selected, required this.onSelected, super.key});

  final SearchFilter selected;
  final ValueChanged<SearchFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: context.l10n.searchFiltersLabel,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSizes.spaceMd,
        ),
        child: Row(
          spacing: AppSizes.spaceSm,
          children: [
            for (final filter in SearchFilter.values)
              ChoiceChip(
                label: Text(filterLabel(filter, context.l10n)),
                selected: filter == selected,
                onSelected: (_) => onSelected(filter),
              ),
          ],
        ),
      ),
    );
  }
}
