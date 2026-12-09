import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/legal/presentation/legal_document.dart';

/// Liens vers les pages légales, pour les écrans publics (US-PRIVACY-06).
class LegalLinks extends StatelessWidget {
  const new({required this.onOpen, super.key});

  final ValueChanged<LegalDocument> onOpen;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSizes.spaceSm,
      children: [
        for (final document in LegalDocument.values)
          AppButton(
            label: document.title(context.l10n),
            onPressed: () => onOpen(document),
            variant: AppButtonVariant.text,
          ),
      ],
    );
  }
}
