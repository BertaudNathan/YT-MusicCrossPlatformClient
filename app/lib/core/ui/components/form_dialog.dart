import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Ouvre une boîte de dialogue qui contient un formulaire : son titre, un
/// bouton qui la ferme, puis ce que construit [builder], qui la ferme avec
/// `Navigator.pop` et sa réponse. Un clic ou un toucher en dehors d'elle, ou
/// Échap, la ferme sans réponse (`null`).
Future<T?> showFormDialog<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => showDialog<T>(
  context: context,
  builder: (context) => _FormDialog(title: title, content: builder(context)),
);

class _FormDialog extends StatelessWidget {
  const new({required this.title, required this.content});

  final String title;
  final Widget content;

  @override
  Widget build(BuildContext context) => Dialog(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.dialogMaxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(title: title),
          Flexible(child: content),
        ],
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const new({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: AppSizes.spaceLg,
      end: AppSizes.spaceSm,
      top: AppSizes.spaceSm,
    ),
    child: Row(
      children: [
        Expanded(
          child: AppHeading(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
        AppIconButton(
          icon: Icons.close,
          label: context.l10n.dialogClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}
