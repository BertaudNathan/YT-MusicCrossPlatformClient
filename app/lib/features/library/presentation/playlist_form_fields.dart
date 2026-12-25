import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';
import 'package:ytmusic_client/features/library/presentation/library_playlist_list.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Qui peut voir la playlist : une liste des trois visibilités, et sous
/// elle ce que permet celle choisie.
class PlaylistVisibilityField extends StatelessWidget {
  const new({required this.value, required this.onChanged, super.key});

  final PlaylistVisibility value;
  final ValueChanged<PlaylistVisibility> onChanged;

  static String _detail(PlaylistVisibility visibility, AppLocalizations l10n) =>
      switch (visibility) {
        PlaylistVisibility.public => l10n.playlistFormPublicDetail,
        PlaylistVisibility.unlisted => l10n.playlistFormUnlistedDetail,
        PlaylistVisibility.private => l10n.playlistFormPrivateDetail,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DropdownButtonFormField<PlaylistVisibility>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l10n.playlistFormVisibility,
        helperText: _detail(value, l10n),
        helperMaxLines: 3,
      ),
      items: [
        for (final visibility in PlaylistVisibility.values)
          DropdownMenuItem(
            value: visibility,
            child: Text(visibilityLabel(visibility, l10n)),
          ),
      ],
      onChanged: (visibility) {
        if (visibility != null) onChanged(visibility);
      },
    );
  }
}

/// Image de la playlist : la nouvelle si une a été choisie, sinon l'actuelle.
/// Ses actions sont posées sur elle : le crayon en choisit une, la poubelle
/// retire celle choisie. Un refus est dit dessous et annoncé au lecteur
/// d'écran.
class PlaylistImageField extends StatelessWidget {
  const new({
    required this.current,
    required this.kept,
    required this.chosen,
    required this.error,
    required this.onChoose,
    required this.onRemove,
    super.key,
  });

  final ArtworkUrl? current;

  /// Image actuelle gardée sur l'appareil, montrée avant [current].
  final PlaylistImage? kept;
  final PlaylistImage? chosen;

  /// Raison du refus de la dernière image choisie, déjà traduite.
  final String? error;
  final VoidCallback onChoose;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.spaceSm,
      children: [
        SectionHeader(context.l10n.playlistFormImage),
        Stack(
          children: [
            _Preview(current: current, kept: kept, chosen: chosen),
            PositionedDirectional(
              top: AppSizes.spaceXs,
              end: AppSizes.spaceXs,
              child: _ImageButtons(
                chosen: chosen != null,
                onChoose: onChoose,
                onRemove: onRemove,
              ),
            ),
          ],
        ),
        if (error != null) _ImageError(error),
      ],
    );
  }
}

class _ImageButtons extends StatelessWidget {
  const new({
    required this.chosen,
    required this.onChoose,
    required this.onRemove,
  });

  final bool chosen;
  final VoidCallback onChoose;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Sur fond propre : lisibles quelle que soit l'image dessous.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filledTonal(
          icon: const Icon(Icons.edit),
          tooltip: l10n.playlistFormChooseImage,
          onPressed: onChoose,
        ),
        if (chosen)
          AppIconButton(
            icon: Icons.delete_outline,
            label: l10n.playlistFormRemoveImage,
            onPressed: onRemove,
            variant: AppButtonVariant.danger,
          ),
      ],
    );
  }
}

/// Refus de l'image, annoncé dès qu'il paraît.
class _ImageError extends StatelessWidget {
  const new(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}

class _Preview extends StatelessWidget {
  const new({required this.current, required this.kept, required this.chosen});

  final ArtworkUrl? current;
  final PlaylistImage? kept;
  final PlaylistImage? chosen;

  static const double _size = AppSizes.artworkMd;

  @override
  Widget build(BuildContext context) {
    final chosen = this.chosen;
    if (chosen == null) {
      return ArtworkImage(
        uri: current?.uri,
        bytes: kept?.bytes,
        placeholder: Icons.queue_music,
        size: _size,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: Image.memory(
        chosen.bytes,
        width: _size,
        height: _size,
        fit: BoxFit.cover,
        semanticLabel: context.l10n.playlistFormImagePreview,
        errorBuilder: (context, _, _) => Semantics(
          label: context.l10n.playlistFormImagePreview,
          child: const SizedBox.square(
            dimension: _size,
            child: Icon(Icons.broken_image_outlined),
          ),
        ),
      ),
    );
  }
}
