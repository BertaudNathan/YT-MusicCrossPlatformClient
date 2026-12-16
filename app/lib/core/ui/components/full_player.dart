import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/core/ui/components/playback_controls.dart';
import 'package:ytmusic_client/core/ui/components/seek_bar.dart';
import 'package:ytmusic_client/core/ui/components/swipe_area.dart';
import 'package:ytmusic_client/core/ui/components/track_text.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Lecteur plein écran (US-PLAYER-03) : grande pochette, titre, position et
/// commandes agrandies. Défile si l'écran est trop bas (téléphone couché,
/// grand texte). Balayer la pochette change de titre, déplie ou
/// replie la file (US-PLAYER-09, US-QUEUE-06).
class FullPlayer extends StatelessWidget {
  const new({
    required this.title,
    required this.credits,
    required this.artwork,
    required this.playing,
    required this.loading,
    required this.position,
    required this.duration,
    required this.onPrevious,
    required this.onToggle,
    required this.onNext,
    required this.onSeek,
    this.onSwipeUp,
    this.onSwipeDown,
    this.shuffleControl,
    this.repeatControl,
    super.key,
  });

  final String title;

  /// Artistes et album, liés à leur page.
  final List<List<CreditLink>> credits;
  final Uri? artwork;
  final bool playing;
  final bool loading;
  final Duration position;
  final Duration? duration;
  final VoidCallback onPrevious;
  final VoidCallback onToggle;

  /// `null` au dernier titre.
  final VoidCallback? onNext;
  final ValueChanged<Duration> onSeek;

  /// Balayage de la pochette vers le haut (déplier la file).
  final VoidCallback? onSwipeUp;

  /// Balayage de la pochette vers le bas (replier la file, réduire).
  final VoidCallback? onSwipeDown;

  /// Placé avant « Titre précédent » (aléatoire).
  final Widget? shuffleControl;

  /// Placé après « Titre suivant » (répétition).
  final Widget? repeatControl;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(AppSizes.spaceLg),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.artworkLg),
          child: _content(constraints),
        ),
      ),
    ),
  );

  // La pochette prend les balayages ; le reste de la page (au plus la
  // moitié basse, voir _artworkSide) garde le défilement.
  Widget _content(BoxConstraints constraints) => Column(
    spacing: AppSizes.spaceLg,
    children: [
      SwipeArea(
        onSwipeNext: onNext,
        onSwipePrevious: onPrevious,
        onSwipeUp: onSwipeUp,
        onSwipeDown: onSwipeDown,
        child: ArtworkImage(
          uri: artwork,
          placeholder: Icons.music_note,
          size: _artworkSide(constraints),
        ),
      ),
      Semantics(
        customSemanticsActions: creditSemanticsActions(credits),
        child: TrackText(title: title, credits: credits, large: true),
      ),
      SeekBar(position: position, duration: duration, onSeek: onSeek),
      _controls(),
    ],
  );

  // Toute la largeur utile, sans dépasser la moitié de la hauteur : le
  // reste du lecteur reste visible sans défiler, sauf sur un écran très bas.
  static double _artworkSide(BoxConstraints constraints) {
    final width = constraints.maxWidth - 2 * AppSizes.spaceLg;
    final side = math.min(width, constraints.maxHeight / 2);
    return side.clamp(AppSizes.artworkSm, AppSizes.artworkLg);
  }

  Widget _controls() => IconButtonTheme(
    data: IconButtonThemeData(
      style: IconButton.styleFrom(iconSize: AppSizes.iconLg),
    ),
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ?shuffleControl,
        PlaybackControls(
          playing: playing,
          loading: loading,
          onPrevious: onPrevious,
          onToggle: onToggle,
          onNext: onNext,
        ),
        ?repeatControl,
      ],
    ),
  );
}
