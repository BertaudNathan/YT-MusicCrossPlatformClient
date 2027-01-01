import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/artwork_carousel.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/core/ui/components/playback_controls.dart';
import 'package:ytmusic_client/core/ui/components/seek_bar.dart';
import 'package:ytmusic_client/core/ui/components/swipe_area.dart';
import 'package:ytmusic_client/core/ui/components/track_text.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Lecteur plein écran (US-PLAYER-03) : grande pochette, titre, position et
/// commandes agrandies, l'un sous l'autre sur un téléphone ; en paysage, la
/// pochette prend la hauteur et le titre se place à côté des commandes. Dans
/// la moitié laissée par la file, la pochette se réduit pour garder toutes
/// les commandes. Défile si la place manque (grand texte).
///
/// Balayer la pochette sur les côtés fait glisser la voisine et passe à son
/// titre ; balayer le lecteur vers le haut ou le bas déplie ou replie la file
/// (US-PLAYER-09, US-QUEUE-06).
class FullPlayer extends StatelessWidget {
  const new({
    required this.title,
    required this.credits,
    required this.artworks,
    required this.queuePosition,
    required this.onJump,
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

  /// Pochettes des titres de la file, dans l'ordre de lecture.
  final List<Uri?> artworks;

  /// Position du titre en cours dans [artworks].
  final int queuePosition;

  /// Titre de la file dont la pochette a été amenée au doigt.
  final ValueChanged<int> onJump;
  final bool playing;
  final bool loading;
  final Duration position;
  final Duration? duration;
  final VoidCallback onPrevious;
  final VoidCallback onToggle;

  /// `null` au dernier titre.
  final VoidCallback? onNext;
  final ValueChanged<Duration> onSeek;

  /// Balayage vers le haut (déplier la file).
  final VoidCallback? onSwipeUp;

  /// Balayage vers le bas (replier la file, réduire).
  final VoidCallback? onSwipeDown;

  /// Placé avant « Titre précédent » (aléatoire).
  final Widget? shuffleControl;

  /// Placé après « Titre suivant » (répétition).
  final Widget? repeatControl;

  @override
  Widget build(BuildContext context) => _vertical(
    LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final wide =
            size.width >= AppSizes.compactWidth && size.width > size.height;
        final short = !wide && size.height < AppSizes.shortHeight;
        final padding = short ? AppSizes.spaceMd : AppSizes.spaceLg;
        return SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(padding),
          child: switch ((wide, short)) {
            (true, _) => _wide(context, size),
            (_, true) => _short(),
            _ => _tall(size),
          },
        );
      },
    ),
  );

  /// Gestes qui déplient et replient la file. Une page qui défile garde les
  /// siens : il reste ceux de la pochette.
  Widget _vertical(Widget child) =>
      SwipeArea(onSwipeUp: onSwipeUp, onSwipeDown: onSwipeDown, child: child);

  Widget _tall(Size size) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.artworkLg),
      child: Column(
        spacing: AppSizes.spaceLg,
        children: [
          _artwork(_tallSide(size)),
          _title(centered: true),
          _seekBar(),
          _controls(),
        ],
      ),
    ),
  );

  Widget _wide(BuildContext context, Size size) => Column(
    spacing: AppSizes.spaceMd,
    children: [
      _artwork(_wideSide(context, size)),
      _seekBar(),
      Row(
        spacing: AppSizes.spaceMd,
        children: [
          Expanded(child: _title()),
          _controls(),
          // Commandes au milieu de la page, si le titre garde assez de place.
          if (size.width >= AppSizes.expandedWidth) const Spacer(),
        ],
      ),
    ],
  );

  Widget _short() => Column(
    spacing: AppSizes.spaceSm,
    children: [
      SwipeArea(
        onSwipeNext: onNext,
        onSwipePrevious: onPrevious,
        child: Row(
          spacing: AppSizes.spaceMd,
          children: [
            ArtworkImage(
              uri: artworks.elementAtOrNull(queuePosition),
              placeholder: Icons.music_note,
            ),
            Expanded(child: _title()),
          ],
        ),
      ),
      _seekBar(),
      _controls(),
    ],
  );

  Widget _artwork(double side) => _vertical(
    ArtworkCarousel(
      artworks: artworks,
      current: queuePosition,
      side: side,
      placeholder: Icons.music_note,
      onSettled: onJump,
    ),
  );

  // Titre de la page : la barre du haut n'en a pas.
  Widget _title({bool centered = false}) => Semantics(
    customSemanticsActions: creditSemanticsActions(credits),
    child: AppHeading(
      level: 1,
      child: TrackText(
        title: title,
        credits: credits,
        large: true,
        centered: centered,
      ),
    ),
  );

  Widget _seekBar() =>
      SeekBar(position: position, duration: duration, onSeek: onSeek);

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

// Toute la largeur utile, sans dépasser la moitié de la hauteur : le
// reste du lecteur reste visible sans défiler, sauf sur un écran très bas.
double _tallSide(Size size) {
  final side = math.min(size.width - 2 * AppSizes.spaceLg, size.height / 2);
  return side.clamp(AppSizes.artworkSm, AppSizes.artworkLg);
}

// Ce que la position, le titre et les commandes laissent de la hauteur.
double _wideSide(BuildContext context, Size size) {
  const text = 2 * AppSizes.iconLg;
  final row = MediaQuery.textScalerOf(context).scale(text);
  final rest =
      2 * (AppSizes.spaceLg + AppSizes.spaceMd) + AppSizes.minTapTarget + row;
  return (size.height - rest).clamp(AppSizes.artworkSm, AppSizes.artworkXl);
}
