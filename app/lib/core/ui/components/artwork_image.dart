import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/artwork_images.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Pochette carrée (ou ronde pour un artiste), décorative : le titre voisin
/// porte l'information, l'image est donc ignorée des lecteurs d'écran.
/// L'image gardée sur l'appareil ([bytes]) passe avant celle de [uri]. Sans
/// image ou si elle ne charge pas, un pictogramme la remplace. L'image de
/// [uri] vient des [ArtworkImages] de l'app.
class ArtworkImage extends StatelessWidget {
  const new({
    required this.uri,
    required this.placeholder,
    this.bytes,
    this.size = AppSizes.artworkSm,
    this.round = false,
    super.key,
  });

  /// Image à afficher, déjà validée (adresse sûre), ou `null`.
  final Uri? uri;

  /// Image gardée sur l'appareil (PNG ou JPEG), ou `null`.
  final Uint8List? bytes;

  /// Pictogramme affiché sans image.
  final IconData placeholder;
  final double size;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final fallback = _Placeholder(icon: placeholder, size: size);
    final image = _picture(
      fallback,
      _decodedSide(size * MediaQuery.devicePixelRatioOf(context)),
      ArtworkImages.of(context),
    );
    return ExcludeSemantics(
      child: round
          ? ClipOval(child: image)
          : ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              child: image,
            ),
    );
  }

  /// L'image gardée, sinon celle de [uri], sinon [fallback]. Décodée près
  /// de la taille affichée, pas à celle servie (1080 px) : une longue liste
  /// de vignettes ne remplit pas la mémoire. Par la hauteur : le petit côté
  /// des images vidéo (4:3), que `cover` remplit. Pendant un nouveau
  /// décodage, l'ancienne image reste affichée.
  Widget _picture(Widget fallback, int decoded, ArtworkImageOf imageOf) {
    final bytes = this.bytes;
    final uri = this.uri;
    if (bytes != null) {
      return Image.memory(
        bytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheHeight: decoded,
        gaplessPlayback: true,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (uri == null) return fallback;
    return Image(
      // Gardée sur le disque par l'app : visible hors-ligne.
      image: ResizeImage.resizeIfNeeded(null, decoded, imageOf(uri)),
      width: size,
      height: size,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => fallback,
    );
  }

  /// Puissance de deux au moins égale à [pixels]. Chaque taille décodée est
  /// une image à part, téléchargée à nouveau : la pochette du lecteur qui
  /// rétrécit pendant l'animation de la file ne doit pas en changer à
  /// chaque image, sinon elle clignote.
  static int _decodedSide(double pixels) {
    var side = 1;
    while (side < pixels) {
      side *= 2;
    }
    return side;
  }
}

class _Placeholder extends StatelessWidget {
  const new({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: ColoredBox(
        color: colors.surfaceContainer,
        child: Icon(icon, color: colors.onSurfaceVariant),
      ),
    );
  }
}
