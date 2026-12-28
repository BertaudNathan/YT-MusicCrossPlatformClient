import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/artwork_url.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/domain/playlist_draft.dart';
import 'package:ytmusic_client/features/library/domain/playlist_image.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_field_messages.dart';
import 'package:ytmusic_client/features/library/presentation/playlist_form_fields.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Playlist à modifier, telle qu'elle est.
typedef PlaylistFormInitial = ({
  String title,
  String description,
  PlaylistVisibility visibility,
  ArtworkUrl? artwork,

  // Image gardée sur l'appareil, montrée à la place de la pochette.
  PlaylistImage? image,
});

/// Formulaire de création (US-PLAYLIST-01) et de modification
/// (US-PLAYLIST-04) d'une playlist : nom, description, visibilité, image.
/// Sans [initial], il crée ; sinon il part de la playlist. Rien n'est envoyé
/// tant qu'un champ enfreint les règles de YouTube ; le premier champ refusé
/// prend le focus.
class PlaylistForm extends StatefulWidget {
  const new({
    required this.pickImage,
    required this.onSubmit,
    this.initial,
    super.key,
  });

  final PlaylistFormInitial? initial;

  /// Octets de l'image choisie, ou `null` si le choix est abandonné.
  final Future<Uint8List?> Function() pickImage;

  /// Enregistre ; le bouton reste désactivé jusqu'à la fin.
  final Future<void> Function(PlaylistDraft draft) onSubmit;

  @override
  State<PlaylistForm> createState() => _PlaylistFormState();
}

class _PlaylistFormState extends State<PlaylistForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _description = TextEditingController(
    text: widget.initial?.description,
  );
  final _titleFocus = FocusNode();
  final _descriptionFocus = FocusNode();
  late PlaylistVisibility _visibility =
      widget.initial?.visibility ?? PlaylistVisibility.private;
  PlaylistImage? _image;
  PlaylistFieldFailure? _imageFailure;
  var _submitting = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _titleFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Les champs défilent ; le bouton reste en vue, même au clavier.
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: _fields(l10n)),
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
            child: AppButton(
              label: widget.initial == null
                  ? l10n.playlistFormCreate
                  : l10n.playlistFormSave,
              onPressed: _submitting ? null : () => unawaited(_submit()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fields(AppLocalizations l10n) => SingleChildScrollView(
    padding: const EdgeInsetsDirectional.only(
      start: AppSizes.spaceMd,
      end: AppSizes.spaceMd,
      top: AppSizes.spaceMd,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.spaceMd,
      children: [
        ..._textFields(l10n),
        PlaylistVisibilityField(
          value: _visibility,
          onChanged: (visibility) => setState(() => _visibility = visibility),
        ),
        _imageField(l10n),
      ],
    ),
  );

  List<Widget> _textFields(AppLocalizations l10n) => [
    _TextField(
      controller: _title,
      focusNode: _titleFocus,
      label: l10n.playlistFormName,
      maxLength: PlaylistTitle.maxLength,
      validate: PlaylistTitle.create,
    ),
    _TextField(
      controller: _description,
      focusNode: _descriptionFocus,
      label: l10n.playlistFormDescription,
      maxLength: PlaylistDescription.maxLength,
      validate: PlaylistDescription.create,
      multiline: true,
    ),
  ];

  Widget _imageField(AppLocalizations l10n) {
    final failure = _imageFailure;
    return PlaylistImageField(
      current: widget.initial?.artwork,
      kept: widget.initial?.image,
      chosen: _image,
      error: failure == null ? null : playlistFieldMessage(failure, l10n),
      onChoose: () => unawaited(_pickImage()),
      onRemove: () => setState(() => _image = null),
    );
  }

  Future<void> _pickImage() async {
    final bytes = await widget.pickImage();
    if (bytes == null || !mounted) return;
    setState(() {
      switch (PlaylistImage.create(bytes)) {
        case Success(:final value):
          _image = value;
          _imageFailure = null;
        case Err(:final failure):
          _imageFailure = failure;
      }
    });
  }

  Future<void> _submit() async {
    final draft = _draft();
    if (draft == null) return _focusFirstRefused();
    setState(() => _submitting = true);
    try {
      await widget.onSubmit(draft);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  /// Ce qui est saisi, ou `null` si un champ est refusé (alors affiché).
  PlaylistDraft? _draft() {
    if (!(_form.currentState?.validate() ?? false)) return null;
    final title = PlaylistTitle.create(_title.text);
    final description = PlaylistDescription.create(_description.text);
    return switch ((title, description)) {
      (Success(value: final title), Success(value: final description)) =>
        PlaylistDraft(
          title: title,
          description: description,
          visibility: _visibility,
          image: _image,
        ),
      _ => null,
    };
  }

  void _focusFirstRefused() {
    final titleRefused = PlaylistTitle.create(_title.text) is Err;
    (titleRefused ? _titleFocus : _descriptionFocus).requestFocus();
  }
}

/// Champ de texte dont [validate] dit s'il est refusé, et pourquoi.
class _TextField extends StatelessWidget {
  const new({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.maxLength,
    required this.validate,
    this.multiline = false,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String label;
  final int maxLength;
  final Result<Object, PlaylistFieldFailure> Function(String raw) validate;
  final bool multiline;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    focusNode: focusNode,
    maxLength: maxLength,
    minLines: multiline ? 3 : 1,
    maxLines: multiline ? null : 1,
    keyboardType: multiline ? TextInputType.multiline : TextInputType.text,
    textInputAction: multiline ? null : TextInputAction.next,
    decoration: InputDecoration(labelText: label),
    validator: (raw) => validate(raw ?? '').fold(
      (_) => null,
      (failure) => playlistFieldMessage(failure, context.l10n),
    ),
  );
}
