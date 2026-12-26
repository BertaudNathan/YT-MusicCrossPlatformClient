import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Bouton « Effacer le texte » d'un champ, visible seulement quand le champ
/// en contient.
class ClearTextButton extends StatelessWidget {
  const new({required this.text, required this.onCleared, super.key});

  final TextEditingController text;

  /// Vider le champ par programme ne déclenche pas `onChanged` : le bouton
  /// le signale lui-même.
  final ValueChanged<String> onCleared;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) => value.text.isEmpty
          ? const SizedBox.shrink()
          : AppIconButton(
              icon: Icons.clear,
              label: context.l10n.searchClearFieldButton,
              onPressed: () {
                text.clear();
                onCleared('');
              },
            ),
    );
  }
}
