import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/form_dialog.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/presentation/library_providers.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_form.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_image_crop.dart';

/// Ouvre le formulaire d'une playlist dans une boîte de dialogue : vide pour
/// la créer, rempli avec [initial] pour la modifier. Renvoie ce qui a été
/// enregistré par [onSubmit], ou `null` si la boîte est fermée sans
/// enregistrer.
Future<PlaylistDraft?> showPlaylistDialog(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required Future<void> Function(PlaylistDraft draft) onSubmit,
  PlaylistFormInitial? initial,
}) {
  final picker = ref.read(playlistImagePickerProvider);
  final cropper = ref.read(squareImageCropperProvider);
  return showFormDialog<PlaylistDraft>(
    context,
    title: title,
    builder: (dialog) => PlaylistForm(
      initial: initial,
      pickImage: () =>
          pickSquareImage(dialog, pick: picker.call, cropper: cropper),
      onSubmit: (draft) async {
        await onSubmit(draft);
        if (dialog.mounted) Navigator.of(dialog).pop(draft);
      },
    ),
  );
}
