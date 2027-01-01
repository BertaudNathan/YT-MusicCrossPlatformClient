import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/artwork_image.dart';
import 'package:ytmusic_client/core/ui/components/split_page.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// En-tête d'une page album ou artiste : pochette, titre annoncé comme
/// titre de page, puis [details].
class CatalogPageHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.artwork,
    required this.placeholder,
    this.artworkBytes,
    this.titleAction,
    this.round = false,
    this.details = const [],
    super.key,
  });

  final String title;
  final Uri? artwork;
  final IconData placeholder;

  /// Pochette gardée sur l'appareil, montrée à la place de [artwork].
  final Uint8List? artworkBytes;

  /// Pochette ronde : un artiste.
  final bool round;
  final List<Widget> details;

  /// Bouton à côté du titre : le modifier.
  final Widget? titleAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
    child: Column(
      spacing: AppSizes.spaceSm,
      children: [
        ArtworkImage(
          uri: artwork,
          bytes: artworkBytes,
          placeholder: placeholder,
          size: SplitPage.isSplit(context)
              ? AppSizes.artworkWide
              : AppSizes.artworkMd,
          round: round,
        ),
        _title(context),
        ...details,
      ],
    ),
  );

  Widget _title(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Flexible(
        child: AppHeading(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ),
      ?titleAction,
    ],
  );
}
