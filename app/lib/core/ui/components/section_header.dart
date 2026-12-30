import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Titre d'une section de page, annoncé comme titre par les lecteurs
/// d'écran pour qu'on puisse sauter d'une section à l'autre.
class SectionHeader extends StatelessWidget {
  const new(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      AppSizes.spaceMd,
      AppSizes.spaceLg,
      AppSizes.spaceMd,
      AppSizes.spaceSm,
    ),
    child: AppHeading(
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}
