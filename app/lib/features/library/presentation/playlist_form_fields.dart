import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Qui peut voir la playlist, chaque choix expliqué.
class PlaylistVisibilityField extends StatelessWidget {
  const new({required this.value, required this.onChanged, super.key});

  final PlaylistVisibility value;
  final ValueChanged<PlaylistVisibility> onChanged;

  static List<(PlaylistVisibility, String, String)> _choices(
    AppLocalizations l10n,
  ) => [
    (
      PlaylistVisibility.public,
      l10n.libraryVisibilityPublic,
      l10n.playlistFormPublicDetail,
    ),
    (
      PlaylistVisibility.unlisted,
      l10n.libraryVisibilityUnlisted,
      l10n.playlistFormUnlistedDetail,
    ),
    (
      PlaylistVisibility.private,
      l10n.libraryVisibilityPrivate,
      l10n.playlistFormPrivateDetail,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RadioGroup<PlaylistVisibility>(
      groupValue: value,
      onChanged: (visibility) {
        if (visibility != null) onChanged(visibility);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(l10n.playlistFormVisibility),
          for (final (visibility, label, detail) in _choices(l10n))
            RadioListTile<PlaylistVisibility>(
              value: visibility,
              title: Text(label),
              subtitle: Text(detail),
            ),
        ],
      ),
    );
  }
}

/// Image de la playlist : la nouvelle si une a été choisie, sinon l'actuelle.
/// Un refus est dit sous les boutons et annoncé au lecteur d'écran.
class PlaylistImageField extends StatelessWidget {
  const new({
    required this.current,
    required this.chosen,
    required this.error,
    required this.onChoose,
    required this.onRemove,
    super.key,
  });

  final ArtworkUrl? current;
  final PlaylistImage? chosen;

  /// Raison du refus de la dernière image choisie, déjà traduite.
  final String? error;
  final VoidCallback onChoose;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = this.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.spaceSm,
      children: [
        SectionHeader(l10n.playlistFormImage),
        _Preview(current: current, chosen: chosen),
        Text(l10n.playlistFormImageHint),
        _ImageButtons(
          chosen: chosen != null,
          onChoose: onChoose,
          onRemove: onRemove,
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
    return Wrap(
      spacing: AppSizes.spaceSm,
      runSpacing: AppSizes.spaceSm,
      children: [
        AppButton(
          label: l10n.playlistFormChooseImage,
          onPressed: onChoose,
          variant: AppButtonVariant.secondary,
        ),
        if (chosen)
          AppButton(
            label: l10n.playlistFormRemoveImage,
            onPressed: onRemove,
            variant: AppButtonVariant.text,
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
  const new({required this.current, required this.chosen});

  final ArtworkUrl? current;
  final PlaylistImage? chosen;

  @override
  Widget build(BuildContext context) {
    final chosen = this.chosen;
    if (chosen == null) {
      return ArtworkImage(
        uri: current?.uri,
        placeholder: Icons.queue_music,
        size: AppSizes.artworkProfile,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: Image.memory(
        chosen.bytes,
        width: AppSizes.artworkProfile,
        height: AppSizes.artworkProfile,
        fit: BoxFit.cover,
        semanticLabel: context.l10n.playlistFormImagePreview,
        errorBuilder: (context, _, _) => const SizedBox.square(
          dimension: AppSizes.artworkProfile,
          child: Icon(Icons.broken_image_outlined),
        ),
      ),
    );
  }
}
