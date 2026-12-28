import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/clear_text_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

/// Champ de recherche : chaque frappe est signalée ([onChanged]), la touche
/// Entrée (ou « Rechercher » du clavier) valide ([onSubmitted]) ; un bouton
/// vide le texte.
class SearchField extends StatelessWidget {
  const new({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    super.key,
  });

  /// Texte, tenu par la page qui peut le remplir (recherche récente).
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSizes.spaceMd,
        AppSizes.spaceSm,
        AppSizes.spaceMd,
        0,
      ),
      child: TextField(
        controller: controller,
        autofocus: true,
        maxLength: SearchQuery.maxLength,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          labelText: context.l10n.searchFieldLabel,
          prefixIcon: const ExcludeSemantics(child: Icon(Icons.search)),
          suffixIcon: ClearTextButton(text: controller, onCleared: onChanged),
          counterText: '',
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
