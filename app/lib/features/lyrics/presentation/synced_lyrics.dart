import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_durations.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/presentation/lyrics_text.dart';
import 'package:ytmusic_client/features/player/presentation/player_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/lyrics_follow_controller.dart';

/// Paroles qui suivent la musique (US-LYRICS-02) : la ligne chantée ressort
/// et reste en vue ; toucher une ligne y place la lecture.
///
/// Faire défiler soi-même suspend le suivi un moment. Il n'a pas lieu avec un
/// lecteur d'écran, dont il déplacerait la lecture.
class SyncedLyrics extends ConsumerStatefulWidget {
  const new(this.lyrics, {super.key});

  final Lyrics lyrics;

  @override
  ConsumerState<SyncedLyrics> createState() => _SyncedLyricsState();
}

class _SyncedLyricsState extends ConsumerState<SyncedLyrics> {
  /// Place de la ligne chantée dans la hauteur du panneau.
  static const double _alignment = 0.35;

  late final List<GlobalKey> _keys = [
    for (final _ in widget.lyrics.lines) GlobalKey(),
  ];
  int? _current;

  /// Déplacements lancés par le suivi, pas par l'utilisateur.
  int _moves = 0;

  /// Court tant que l'utilisateur vient de faire défiler.
  Timer? _handsOff;

  @override
  void dispose() {
    _handsOff?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(
      playerControllerProvider.select(
        (state) => widget.lyrics.lineAt(state.position),
      ),
    );
    ref.listen(lyricsFollowProvider, (_, _) => _resume());
    if (current != _current) {
      _current = current;
      _follow();
    }
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: _onScroll,
      child: SingleChildScrollView(
        primary: false,
        child: LyricsColumn(
          source: widget.lyrics.source,
          children: [
            for (final (index, line) in widget.lyrics.lines.indexed)
              _SyncedLine(
                line,
                key: _keys[index],
                current: index == current,
                onTap: () => _play(line),
              ),
          ],
        ),
      ),
    );
  }

  bool _onScroll(ScrollUpdateNotification _) {
    if (_moves == 0) {
      _handsOff?.cancel();
      _handsOff = Timer(AppDurations.handsOff, _resume);
    }
    return false;
  }

  void _play(LyricsLine line) {
    final start = line.start;
    if (start == null) return;
    _resume();
    unawaited(ref.read(playerControllerProvider.notifier).seek(start));
  }

  void _resume() {
    _handsOff?.cancel();
    _handsOff = null;
    _follow();
  }

  /// Après l'image suivante : la ligne en gras peut avoir changé de hauteur.
  void _follow() => WidgetsBinding.instance
    ..addPostFrameCallback((_) => unawaited(_showCurrent()))
    ..ensureVisualUpdate();

  Future<void> _showCurrent() async {
    final current = _current;
    if (!mounted || current == null || _handsOff != null) return;
    if (!ref.read(lyricsFollowProvider)) return;
    if (MediaQuery.accessibleNavigationOf(context)) return;
    final line = _keys[current].currentContext;
    if (line == null) return;
    _moves++;
    await Scrollable.ensureVisible(
      line,
      alignment: _alignment,
      duration: AppDurations.of(context, AppDurations.panel),
      curve: Curves.easeOutCubic,
    );
    _moves--;
  }
}

/// Ligne minutée. Aucune annonce quand elle devient la ligne chantée : elle se
/// dit « sélectionnée » à qui la lit.
class _SyncedLine extends StatelessWidget {
  const new(this.line, {required this.current, required this.onTap, super.key});

  final LyricsLine line;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (line.text.isEmpty) return const SizedBox(height: AppSizes.spaceMd);
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: current,
        onTapHint: context.l10n.lyricsPlayFromHere,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                line.text,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: current
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurfaceVariant,
                  // Jamais la couleur seule (WCAG 1.4.1).
                  fontWeight: current ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
