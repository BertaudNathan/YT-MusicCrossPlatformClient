import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/duration_text.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Position dans le titre, déplaçable. La lecture saute à la position
/// choisie quand le curseur est relâché ; le lecteur d'écran lit
/// « 1:05 sur 5:38 ».
class SeekBar extends StatefulWidget {
  const new({
    required this.position,
    required this.duration,
    required this.onSeek,
    super.key,
  });

  final Duration position;

  /// Durée du titre ; inconnue, le curseur est désactivé.
  final Duration? duration;
  final ValueChanged<Duration> onSeek;

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  static const _step = Duration(seconds: 10);

  // Position suivie pendant le déplacement du curseur, en millisecondes.
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final max = (widget.duration?.inMilliseconds ?? 0).toDouble();
    final value = _dragged ?? widget.position.inMilliseconds.toDouble();
    final shown = Duration(milliseconds: value.clamp(0, max).round());
    return Row(
      children: [
        Text(durationText(shown, l10n)),
        Expanded(
          child: _described(
            context,
            shown,
            Slider(
              max: max == 0 ? 1 : max,
              value: max == 0 ? 0 : value.clamp(0, max),
              onChanged: max == 0 ? null : _drag,
              onChangeEnd: max == 0 ? null : _seek,
            ),
          ),
        ),
        Text(durationText(widget.duration ?? Duration.zero, l10n)),
      ],
    );
  }

  // Un seul nœud, décrit ici plutôt que fusionné avec celui du curseur : le
  // pont d'accessibilité de Windows perd sinon le fil de l'arbre à chaque
  // mise à jour de la position. Le lecteur d'écran avance par pas de 10 s.
  Widget _described(BuildContext context, Duration shown, Widget slider) {
    final total = widget.duration;
    if (total == null || total == Duration.zero) {
      return Semantics(label: context.l10n.playerSeekLabel, child: slider);
    }
    Duration at(Duration step) => Duration(
      milliseconds: (shown + step).inMilliseconds.clamp(
        0,
        total.inMilliseconds,
      ),
    );
    String read(Duration at) => context.l10n.playerPositionValue(
      durationText(at, context.l10n),
      durationText(total, context.l10n),
    );
    return Semantics(
      slider: true,
      enabled: true,
      label: context.l10n.playerSeekLabel,
      value: read(shown),
      increasedValue: read(at(_step)),
      decreasedValue: read(at(-_step)),
      onIncrease: () => widget.onSeek(at(_step)),
      onDecrease: () => widget.onSeek(at(-_step)),
      excludeSemantics: true,
      child: slider,
    );
  }

  void _drag(double milliseconds) => setState(() => _dragged = milliseconds);

  void _seek(double milliseconds) {
    setState(() => _dragged = null);
    widget.onSeek(Duration(milliseconds: milliseconds.round()));
  }
}
