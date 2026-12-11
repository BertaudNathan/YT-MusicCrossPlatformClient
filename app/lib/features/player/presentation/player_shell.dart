import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/player/presentation/player_bar.dart';

/// Pages du compte connecté, avec le mini-lecteur dessous : il reste visible
/// d'une page à l'autre.
class PlayerShell extends StatelessWidget {
  const new({required this.child, this.onOpenQueue, super.key});

  final Widget child;

  /// Ouvre la file d'attente ; `null` quand on y est déjà.
  final VoidCallback? onOpenQueue;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: child),
        PlayerBar(onOpenQueue: onOpenQueue),
      ],
    );
  }
}
