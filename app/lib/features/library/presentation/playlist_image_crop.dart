import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/form_dialog.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/infrastructure/square_image_cropper.dart';

/// Photo choisie par [pick], recadrée en carré par l'utilisateur, puis
/// découpée par [cropper] ; `null` si l'un ou l'autre est abandonné. Une
/// photo illisible est rendue telle quelle, pour que sa validation dise
/// pourquoi elle est refusée.
Future<Uint8List?> pickSquareImage(
  BuildContext context, {
  required Future<Uint8List?> Function() pick,
  required SquareImageCropper cropper,
}) async {
  final picked = await pick();
  if (picked == null) return null;
  final prepared = await cropper.prepare(picked);
  if (prepared == null) return picked;
  if (!context.mounted) return null;
  final crop = await showSquareCrop(context, prepared);
  if (crop == null) return null;
  return await cropper.crop(prepared, crop);
}

/// Montre [image] dans un carré où la déplacer et zoomer ; rend le carré
/// gardé, ou `null` si le recadrage est abandonné.
Future<SquareCrop?> showSquareCrop(BuildContext context, PreparedImage image) =>
    showFormDialog<SquareCrop>(
      context,
      title: context.l10n.playlistCropTitle,
      builder: (context) => _SquareCropView(image: image),
    );

/// Carré de l'image que montre une zone de côté [viewport], où l'image
/// couvre la zone puis subit [transform].
SquareCrop squareCropOf({
  required int width,
  required int height,
  required double viewport,
  required Matrix4 transform,
}) {
  final cover = viewport / min(width, height);
  final scale = transform.getMaxScaleOnAxis();
  final translation = transform.getTranslation();
  final side = min(viewport / scale / cover, min(width, height).toDouble());
  final left = (-translation.x / scale / cover).clamp(0, width - side);
  final top = (-translation.y / scale / cover).clamp(0, height - side);
  return (left: left.round(), top: top.round(), side: side.round());
}

class _SquareCropView extends StatefulWidget {
  const new({required this.image});

  final PreparedImage image;

  @override
  State<_SquareCropView> createState() => _SquareCropViewState();
}

class _SquareCropViewState extends State<_SquareCropView> {
  static const double _maxScale = 4;
  static const double _zoomStep = 1.25;

  /// Part de la zone parcourue par un déplacement au bouton.
  static const double _moveStep = 0.1;

  final _transform = TransformationController();
  double _viewport = 0;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  Size get _cover {
    final PreparedImage(:width, :height) = widget.image;
    final ratio = _viewport / min(width, height);
    return Size(width * ratio, height * ratio);
  }

  /// Le milieu de l'image au début, puis où l'utilisateur l'a laissée.
  void _fit(double viewport) {
    if (viewport == _viewport) return;
    _viewport = viewport;
    final cover = _cover;
    _transform.value = Matrix4.translationValues(
      (viewport - cover.width) / 2,
      (viewport - cover.height) / 2,
      0,
    );
  }

  void _zoom(double factor) {
    final current = _transform.value.getMaxScaleOnAxis();
    final scale = (current * factor).clamp(1.0, _maxScale);
    final step = scale / current;
    final middle = _viewport / 2;
    final zoomed = Matrix4.translationValues(middle, middle, 0)
      ..multiply(Matrix4.diagonal3Values(step, step, 1))
      ..multiply(Matrix4.translationValues(-middle, -middle, 0))
      ..multiply(_transform.value);
    setState(() => _transform.value = _inside(zoomed, scale));
  }

  /// Déplace l'image sans la faire glisser (WCAG 2.5.7), vers [way].
  void _move(Offset way) {
    final by = way * _viewport * _moveStep;
    final moved = Matrix4.translationValues(by.dx, by.dy, 0)
      ..multiply(_transform.value);
    final scale = _transform.value.getMaxScaleOnAxis();
    setState(() => _transform.value = _inside(moved, scale));
  }

  /// [matrix], déplacée pour que l'image couvre toujours la zone.
  Matrix4 _inside(Matrix4 matrix, double scale) {
    final cover = _cover * scale;
    final translation = matrix.getTranslation();
    return Matrix4.translationValues(
      translation.x.clamp(_viewport - cover.width, 0.0),
      translation.y.clamp(_viewport - cover.height, 0.0),
      0,
    )..scaleByDouble(scale, scale, 1, 1);
  }

  void _confirm() => Navigator.of(context).pop(
    squareCropOf(
      width: widget.image.width,
      height: widget.image.height,
      viewport: _viewport,
      transform: _transform.value,
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _fit(_viewportFor(constraints));
      return SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSizes.spaceSm,
          children: [
            _viewer(context),
            _ViewButtons(onZoom: _zoom, onMove: _move),
            _Actions(onConfirm: _confirm),
          ],
        ),
      );
    },
  );

  /// Côté de la zone : la place qui reste une fois les boutons posés.
  static double _viewportFor(BoxConstraints constraints) {
    const reserved = AppSizes.minTapTarget * 3 + AppSizes.spaceXl * 2;
    return [
      AppSizes.cropViewport,
      constraints.maxWidth - AppSizes.spaceMd * 2,
      constraints.maxHeight - reserved,
    ].reduce(min).clamp(AppSizes.artworkSm, AppSizes.cropViewport);
  }

  Widget _viewer(BuildContext context) => Semantics(
    label: context.l10n.playlistCropArea,
    image: true,
    child: SizedBox.square(
      dimension: _viewport,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        child: InteractiveViewer(
          transformationController: _transform,
          constrained: false,
          minScale: 1,
          maxScale: _maxScale,
          child: Image.memory(
            widget.image.bytes,
            width: _cover.width,
            height: _cover.height,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => SizedBox.fromSize(size: _cover),
          ),
        ),
      ),
    ),
  );
}

/// Déplacer et zoomer, à la ligne quand la largeur manque.
class _ViewButtons extends StatelessWidget {
  const new({required this.onZoom, required this.onMove});

  final ValueChanged<double> onZoom;
  final ValueChanged<Offset> onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (final (icon, label, way) in [
          (Icons.arrow_back, l10n.playlistCropMoveLeft, const Offset(-1, 0)),
          (Icons.arrow_forward, l10n.playlistCropMoveRight, const Offset(1, 0)),
          (Icons.arrow_upward, l10n.playlistCropMoveUp, const Offset(0, -1)),
          (Icons.arrow_downward, l10n.playlistCropMoveDown, const Offset(0, 1)),
        ])
          AppIconButton(icon: icon, label: label, onPressed: () => onMove(way)),
        AppIconButton(
          icon: Icons.zoom_out,
          label: l10n.playlistCropZoomOut,
          onPressed: () => onZoom(1 / _SquareCropViewState._zoomStep),
        ),
        AppIconButton(
          icon: Icons.zoom_in,
          label: l10n.playlistCropZoomIn,
          onPressed: () => onZoom(_SquareCropViewState._zoomStep),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const new({required this.onConfirm});

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.end,
    spacing: AppSizes.spaceSm,
    runSpacing: AppSizes.spaceSm,
    children: [
      AppButton(
        label: context.l10n.commonCancel,
        onPressed: () => Navigator.of(context).pop(),
        variant: AppButtonVariant.text,
      ),
      AppButton(label: context.l10n.playlistCropConfirm, onPressed: onConfirm),
    ],
  );
}
