import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/credits_text.dart';
import 'package:ytmusic_client/core/ui/components/playback_controls.dart';
import 'package:ytmusic_client/core/ui/components/seek_bar.dart';
import 'package:ytmusic_client/core/ui/components/swipe_area.dart';
import 'package:ytmusic_client/core/ui/components/track_text.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Lecteur réduit, sous les pages : pochette, titre, contrôles et position.
/// Sur un écran étroit, les contrôles passent sur leur propre ligne.
class MiniPlayer extends StatelessWidget {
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
    this.onOpenQueue,
    this.onOpenPlayer,
    this.shuffleControl,
    this.repeatControl,
    super.key,
  });

  final String title;

  /// Artistes et album, liés à leur page. Sur un écran étroit, simple texte :
  /// le doigt qui vise le lecteur ouvrirait un artiste.
  final List<List<CreditLink>> credits;
  final Uri? artwork;
  final bool playing;
  final bool loading;
  final Duration position;
  final Duration? duration;
  final VoidCallback onPrevious;
  final VoidCallback onToggle;
  final VoidCallback? onNext;
  final ValueChanged<Duration> onSeek;

  /// `null` : pas de bouton « File d'attente » (déjà sur la file).
  final VoidCallback? onOpenQueue;

  /// Ouvre le lecteur plein écran, depuis la pochette ou le titre.
  final VoidCallback? onOpenPlayer;

  /// Placé avant « Titre précédent » (aléatoire).
  final Widget? shuffleControl;

  /// Placé après « Titre suivant » (répétition).
  final Widget? repeatControl;

  @override
  Widget build(BuildContext context) {
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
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
    );
    return _Panel(
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ..._rows(context, controls, constraints.maxWidth),
            SeekBar(position: position, duration: duration, onSeek: onSeek),
          ],
        ),
      ),
    );
  }

  // Balayer la zone change de titre ou ouvre le plein écran (US-PLAYER-10).
  Widget _track(BuildContext context, List<List<CreditLink>> credits) =>
      SwipeArea(
        onSwipeNext: onNext,
        onSwipePrevious: onPrevious,
        onSwipeUp: onOpenPlayer,
        child: _OpenPlayer(
          onOpen: onOpenPlayer,
          label: context.l10n.playerOpenFullScreen(
            title,
            creditsPlainText(credits, context.l10n.searchDetailsSeparator),
          ),
          actions: creditSemanticsActions(credits),
          child: Row(
            spacing: AppSizes.spaceMd,
            children: [
              ArtworkImage(uri: artwork, placeholder: Icons.music_note),
              Expanded(
                child: TrackText(title: title, credits: credits),
              ),
            ],
          ),
        ),
      );

  List<Widget> _rows(BuildContext context, Widget controls, double width) {
    final compact = width < AppSizes.compactWidth;
    final open = onOpenQueue;
    return [
      Row(
        spacing: AppSizes.spaceMd,
        children: [
          Expanded(
            child: _track(
              context,
              compact ? creditsWithoutLinks(credits) : credits,
            ),
          ),
          if (!compact) controls,
          if (open != null)
            AppIconButton(
              icon: Icons.queue_music,
              label: context.l10n.playerQueueButtonLabel,
              onPressed: open,
            ),
        ],
      ),
      if (compact) controls,
    ];
  }
}

/// Fond et marges du mini-lecteur.
class _Panel extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSizes.spaceMd,
        vertical: AppSizes.spaceSm,
      ),
      child: child,
    ),
  );
}

/// Zone de la pochette et du titre, qui ouvre le lecteur plein écran. Un
/// seul nœud d'accessibilité, au libellé complet : fusionner ses enfants fait
/// perdre le fil de l'arbre au pont d'accessibilité de Windows.
class _OpenPlayer extends StatelessWidget {
  const new({
    required this.onOpen,
    required this.label,
    required this.actions,
    required this.child,
  });

  final VoidCallback? onOpen;
  final String label;

  /// Liens des crédits : le nœud exclut ceux de son contenu.
  final Map<CustomSemanticsAction, VoidCallback> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final open = onOpen;
    if (open == null) return child;
    return Semantics(
      button: true,
      label: label,
      onTap: open,
      customSemanticsActions: actions,
      excludeSemantics: true,
      child: InkWell(
        onTap: open,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        child: child,
      ),
    );
  }
}
