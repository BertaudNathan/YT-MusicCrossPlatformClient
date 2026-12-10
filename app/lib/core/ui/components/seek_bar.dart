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
  // Position suivie pendant le déplacement du curseur, en millisecondes.
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final max = (widget.duration?.inMilliseconds ?? 0).toDouble();
    final value = _dragged ?? widget.position.inMilliseconds.toDouble();
    final shown = Duration(milliseconds: value.clamp(0, max).round());
    final total = widget.duration ?? Duration.zero;
    return Row(
      children: [
        Text(durationText(shown, l10n)),
        Expanded(
          // Libellé et valeur lus ensemble, sur le curseur.
          child: MergeSemantics(
            child: Semantics(
              label: l10n.playerSeekLabel,
              child: Slider(
                max: max == 0 ? 1 : max,
                value: max == 0 ? 0 : value.clamp(0, max),
                semanticFormatterCallback: (_) => l10n.playerPositionValue(
                  durationText(shown, l10n),
                  durationText(total, l10n),
                ),
                onChanged: max == 0 ? null : _drag,
                onChangeEnd: max == 0 ? null : _seek,
              ),
            ),
          ),
        ),
        Text(durationText(total, l10n)),
      ],
    );
  }

  void _drag(double milliseconds) => setState(() => _dragged = milliseconds);

  void _seek(double milliseconds) {
    setState(() => _dragged = null);
    widget.onSeek(Duration(milliseconds: milliseconds.round()));
  }
}
