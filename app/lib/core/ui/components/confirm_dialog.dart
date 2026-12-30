import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';

/// Demande confirmation d'une action : `true` si confirmée, `false` si
/// annulée ou fermée.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      // Un texte agrandi défile, titre compris : jamais coupé.
      scrollable: true,
      title: Text(title),
      content: Text(message),
      actions: [
        AppButton(
          label: cancelLabel,
          onPressed: () => Navigator.of(context).pop(false),
          variant: AppButtonVariant.text,
        ),
        AppButton(
          label: confirmLabel,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Réponse à une confirmation avec option : l'option est-elle cochée ?
typedef ConfirmChoice = ({bool option});

/// Demande confirmation d'une action qui propose une option, décochée par
/// défaut (ex. supprimer aussi les données) : `null` si annulée ou fermée.
Future<ConfirmChoice?> showConfirmWithOptionDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  required String optionLabel,
  String? optionDetail,
}) => showDialog<ConfirmChoice>(
  context: context,
  builder: (context) => _OptionDialog(
    title: title,
    message: message,
    actions: (confirmLabel: confirmLabel, cancelLabel: cancelLabel),
    option: (label: optionLabel, detail: optionDetail),
  ),
);

class _OptionDialog extends StatefulWidget {
  const new({
    required this.title,
    required this.message,
    required this.actions,
    required this.option,
  });

  final String title;
  final String message;
  final ({String confirmLabel, String cancelLabel}) actions;
  final ({String label, String? detail}) option;

  @override
  State<_OptionDialog> createState() => _OptionDialogState();
}

class _OptionDialogState extends State<_OptionDialog> {
  bool _checked = false;

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: _content(),
    actions: [
      AppButton(
        label: widget.actions.cancelLabel,
        onPressed: () => Navigator.of(context).pop(),
        variant: AppButtonVariant.text,
      ),
      AppButton(
        label: widget.actions.confirmLabel,
        onPressed: () => Navigator.of(context).pop((option: _checked)),
      ),
    ],
  );

  Widget _content() {
    final detail = widget.option.detail;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.message),
        CheckboxListTile(
          value: _checked,
          onChanged: (value) => setState(() => _checked = value ?? false),
          title: Text(widget.option.label),
          subtitle: detail == null ? null : Text(detail),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }
}
