import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/player/presentation/player_bar.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';

/// Pages du compte connecté, avec le mini-lecteur dessous : il reste visible
/// d'une page à l'autre. Les contrôles du système (écran verrouillé,
/// notification, touches média) suivent la lecture tant qu'elle existe.
class PlayerShell extends ConsumerWidget {
  const new({required this.child, this.onOpenQueue, super.key});

  final Widget child;

  /// Ouvre la file d'attente ; `null` quand on y est déjà.
  final VoidCallback? onOpenQueue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(systemControlsLinkProvider);
    return Column(
      children: [
        Expanded(child: child),
        PlayerBar(onOpenQueue: onOpenQueue),
      ],
    );
  }
}
