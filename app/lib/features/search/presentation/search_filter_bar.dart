import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/choice_bar.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/search/domain/search_filter.dart';
import 'package:ytmusic_client/features/search/presentation/search_result_details.dart';

/// Choix du genre de résultats.
class SearchFilterBar extends StatelessWidget {
  const new({required this.selected, required this.onSelected, super.key});

  final SearchFilter selected;
  final ValueChanged<SearchFilter> onSelected;

  @override
  Widget build(BuildContext context) => ChoiceBar<SearchFilter>(
    label: context.l10n.searchFiltersLabel,
    choices: SearchFilter.values,
    labelOf: (filter) => filterLabel(filter, context.l10n),
    selected: selected,
    onSelected: onSelected,
  );
}
