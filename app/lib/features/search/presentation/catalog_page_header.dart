import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// En-tête d'une page album ou artiste : pochette, titre annoncé comme
/// titre de page, puis [details].
class CatalogPageHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.artwork,
    required this.placeholder,
    this.round = false,
    this.details = const [],
    super.key,
  });

  final String title;
  final Uri? artwork;
  final IconData placeholder;

  /// Pochette ronde : un artiste.
  final bool round;
  final List<Widget> details;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
    child: Column(
      spacing: AppSizes.spaceSm,
      children: [
        ArtworkImage(
          uri: artwork,
          placeholder: placeholder,
          size: AppSizes.artworkMd,
          round: round,
        ),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        ...details,
      ],
    ),
  );
}
