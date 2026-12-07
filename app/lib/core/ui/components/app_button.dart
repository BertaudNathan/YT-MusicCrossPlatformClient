import 'package:material_ui/material_ui.dart';

/// Bouton d'action principal. La taille minimale (48 dp) et les couleurs
/// viennent du thème ; le libellé sert aussi de label au lecteur d'écran.
class AppButton extends StatelessWidget {
  const new({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(onPressed: onPressed, child: Text(label));
  }
}
