import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/legal/presentation/legal_document.dart';

/// Page légale publique (US-PRIVACY-06), lisible sans être connecté. Le texte
/// est sélectionnable pour copier les adresses qu'il cite.
class LegalPage extends StatelessWidget {
  const new({required this.document, required this.onClose, super.key});

  final LegalDocument document;

  /// Retour à l'écran précédent, ou à l'accueil après un lien direct.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: onClose),
        title: PageHeading(document.title(l10n)),
      ),
      body: SafeArea(
        child: SelectionArea(
          child: SingleChildScrollView(
            // Le clavier la fait défiler aussi sur ordinateur (WCAG 2.1.1).
            primary: true,
            padding: const EdgeInsetsDirectional.all(AppSizes.spaceLg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.maxReadingWidth,
                ),
                child: _LegalBody(sections: document.sections(l10n)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegalBody extends StatelessWidget {
  const new({required this.sections});

  final List<LegalSection> sections;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final section in sections) _LegalSectionView(section: section),
        Text(
          context.l10n.legalLastUpdated(legalLastUpdated),
          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _LegalSectionView extends StatelessWidget {
  const new({required this.section});

  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeading(
            child: Text(section.heading, style: textTheme.titleMedium),
          ),
          const SizedBox(height: AppSizes.spaceSm),
          Text(section.body, style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}
