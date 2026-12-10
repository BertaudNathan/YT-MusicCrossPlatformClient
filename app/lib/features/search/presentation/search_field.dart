import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

/// Champ de recherche : la touche Entrée (ou « Rechercher » du clavier)
/// lance la recherche ; un bouton vide le texte.
class SearchField extends StatefulWidget {
  const new({required this.onSubmitted, super.key});

  final ValueChanged<String> onSubmitted;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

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
        controller: _text,
        autofocus: true,
        maxLength: SearchQuery.maxLength,
        textInputAction: TextInputAction.search,
        onSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          labelText: context.l10n.searchFieldLabel,
          prefixIcon: const ExcludeSemantics(child: Icon(Icons.search)),
          suffixIcon: _ClearButton(text: _text),
          counterText: '',
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

/// Bouton « effacer le texte », visible seulement quand le champ en contient.
class _ClearButton extends StatelessWidget {
  const new({required this.text});

  final TextEditingController text;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) => value.text.isEmpty
          ? const SizedBox.shrink()
          : AppIconButton(
              icon: Icons.clear,
              label: context.l10n.searchClearFieldButton,
              onPressed: text.clear,
            ),
    );
  }
}
