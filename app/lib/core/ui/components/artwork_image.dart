import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Pochette carrée (ou ronde pour un artiste), décorative : le titre voisin
/// porte l'information, l'image est donc ignorée des lecteurs d'écran. Sans
/// image ou si elle ne charge pas, un pictogramme la remplace.
class ArtworkImage extends StatelessWidget {
  const new({
    required this.uri,
    required this.placeholder,
    this.size = AppSizes.artworkSm,
    this.round = false,
    super.key,
  });

  /// Image à afficher, déjà validée (adresse sûre), ou `null`.
  final Uri? uri;

  /// Pictogramme affiché sans image.
  final IconData placeholder;
  final double size;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final fallback = _Placeholder(icon: placeholder, size: size);
    final image = uri == null
        ? fallback
        : Image.network(
            uri.toString(),
            width: size,
            height: size,
            fit: BoxFit.cover,
            // Décodée près de la taille affichée, pas à celle servie
            // (1080 px) : une longue liste de vignettes ne remplit pas la
            // mémoire. Par la hauteur : le petit côté des images vidéo (4:3),
            // que `cover` remplit.
            cacheHeight: _decodedSide(
              size * MediaQuery.devicePixelRatioOf(context),
            ),
            // Pendant un nouveau décodage, l'ancienne image reste affichée.
            gaplessPlayback: true,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => fallback,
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
