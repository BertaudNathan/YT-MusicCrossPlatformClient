import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Statistiques en cours de lecture ou de calcul.
class StatsLoading extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: CircularProgressIndicator(semanticsLabel: context.l10n.statsLoading),
  );
}

/// Statistiques illisibles, avec de quoi réessayer.
class StatsFailed extends StatelessWidget {
  const new({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: Icons.error_outline,
    message: context.l10n.statsFailed,
    actionLabel: context.l10n.searchRetryButton,
    onAction: onRetry,
  );
}
