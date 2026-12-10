import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/player/presentation/player_bar.dart';

/// Pages du compte connecté, avec le mini-lecteur dessous : il reste visible
/// d'une page à l'autre.
class PlayerShell extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: child),
        const PlayerBar(),
      ],
    );
  }
}
