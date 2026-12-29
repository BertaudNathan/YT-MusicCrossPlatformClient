import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Choix d'une seule valeur parmi quelques-unes, en une ligne qui défile sur
/// un petit écran. La valeur choisie porte une coche et est annoncée
/// « sélectionnée » : jamais la couleur seule.
class ChoiceBar<T> extends StatelessWidget {
  const new({
    required this.label,
    required this.choices,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Ce que l'on choisit, pour les lecteurs d'écran.
  final String label;
  final List<T> choices;

  /// Texte affiché d'un choix.
  final String Function(T choice) labelOf;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSizes.spaceMd,
      ),
      child: Row(
        spacing: AppSizes.spaceSm,
        children: [
          for (final choice in choices)
            ChoiceChip(
              label: Text(labelOf(choice)),
              selected: choice == selected,
              onSelected: (_) => onSelected(choice),
            ),
        ],
      ),
    ),
  );
}
