import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';

/// Raccourcis clavier du lecteur (US-PLAYER-04), actifs sur les pages qu'il
/// entoure : espace pour lire ou mettre en pause, flèches pour avancer ou
/// reculer de [skip], Ctrl (ou Cmd) + flèches pour changer de titre.
///
/// Un champ de texte garde ses touches, et l'espace presse toujours le bouton
/// qui a le focus : le clavier reste le moyen d'activer chaque contrôle.
/// Les touches média passent par les contrôles du système (ADR 0012).
class PlayerShortcuts extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  /// Saut des flèches dans le titre.
  static const skip = Duration(seconds: 5);
  static const _back = Duration(seconds: -5);

  static const _shortcuts = <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.space): _TogglePlaybackIntent(),
    SingleActivator(LogicalKeyboardKey.arrowRight): _SeekByIntent(skip),
    SingleActivator(LogicalKeyboardKey.arrowLeft): _SeekByIntent(_back),
    SingleActivator(LogicalKeyboardKey.arrowRight, control: true):
        _NextTrackIntent(),
    SingleActivator(LogicalKeyboardKey.arrowRight, meta: true):
        _NextTrackIntent(),
    SingleActivator(LogicalKeyboardKey.arrowLeft, control: true):
        _PreviousTrackIntent(),
    SingleActivator(LogicalKeyboardKey.arrowLeft, meta: true):
        _PreviousTrackIntent(),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playerControllerProvider);
    final player = ref.read(playerControllerProvider.notifier);
    final loaded = state.track != null;
    return Shortcuts(
      shortcuts: _shortcuts,
      child: Actions(
        actions: {
          _TogglePlaybackIntent: _PlayerAction<_TogglePlaybackIntent>(
            enabled: () => loaded && !_focusActivates(),
            onInvoke: (_) => player.toggle(),
          ),
          _SeekByIntent: _PlayerAction<_SeekByIntent>(
            enabled: () => loaded,
            onInvoke: (intent) => player.seekBy(intent.offset),
          ),
          _NextTrackIntent: _PlayerAction<_NextTrackIntent>(
            enabled: () => state.queue?.hasNext ?? false,
            onInvoke: (_) => player.next(),
          ),
          _PreviousTrackIntent: _PlayerAction<_PreviousTrackIntent>(
            enabled: () => loaded,
            onInvoke: (_) => player.previous(),
          ),
        },
        // Sans focus dans la page, aucune touche ne lui parviendrait.
        child: Focus(autofocus: true, skipTraversal: true, child: child),
      ),
    );
  }

  /// Vrai si l'espace doit presser l'élément qui a le focus (un bouton).
  static bool _focusActivates() {
    final context = primaryFocus?.context;
    if (context == null) return false;
    final action = Actions.maybeFind<ActivateIntent>(context);
    return action != null && action.isEnabled(const ActivateIntent());
  }
}

/// Action du lecteur : désactivée, elle laisse passer la touche. Elle l'est
/// toujours dans un champ de texte, qui garde espace et flèches (Flutter ne
/// les y retient que sur macOS, iOS et le web).
final class _PlayerAction<T extends Intent> extends Action<T> {
  new({required this.enabled, required this.onInvoke});

  final bool Function() enabled;
  final Future<void> Function(T intent) onInvoke;

  @override
  bool isEnabled(T intent) => enabled() && !_typing();

  static bool _typing() =>
      primaryFocus?.context?.findAncestorStateOfType<EditableTextState>() !=
      null;

  @override
  Object? invoke(T intent) {
    unawaited(onInvoke(intent));
    return null;
  }
}

final class _TogglePlaybackIntent extends Intent {
  const new();
}

final class _SeekByIntent extends Intent {
  const new(this.offset);

  final Duration offset;
}

final class _NextTrackIntent extends Intent {
  const new();
}

final class _PreviousTrackIntent extends Intent {
  const new();
}
