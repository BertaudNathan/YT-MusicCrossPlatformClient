import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';

/// Paroles sans minutage (US-LYRICS-01) : un texte à faire défiler soi-même.
class LyricsText extends StatelessWidget {
  const new(this.lyrics, {super.key});

  final Lyrics lyrics;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    primary: false,
    // Atteint au clavier, le texte défile avec ses touches (WCAG 2.1.1).
    child: Focus(
      child: LyricsColumn(
        spacing: AppSizes.spaceSm,
        source: lyrics.source,
        children: [
          for (final line in lyrics.lines)
            if (line.text.isEmpty)
              const SizedBox(height: AppSizes.spaceMd)
            else
              Text(line.text, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    ),
  );
}

/// Lignes de paroles, puis leur source. Un lecteur d'écran les lit une à une.
class LyricsColumn extends StatelessWidget {
  const new({
    required this.children,
    required this.source,
    this.spacing = 0,
    super.key,
  });

  final List<Widget> children;
  final String? source;
  final double spacing;

  @override
  Widget build(BuildContext context) => Semantics(
    explicitChildNodes: true,
    child: Padding(
      padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: [
          ...children,
          if (source case final source?) _source(context, source),
        ],
      ),
    ),
  );

  Widget _source(BuildContext context, String source) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSizes.spaceMd),
      child: Text(
        source,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
