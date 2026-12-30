import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Statistiques en cours de lecture ou de calcul.
class StatsLoading extends StatelessWidget {
  const new({this.label, super.key});

  /// Ce qui est lu, pour les lecteurs d'écran ; par défaut, les statistiques.
  final String? label;

  @override
  Widget build(BuildContext context) => Center(
    child: CircularProgressIndicator(
      semanticsLabel: label ?? context.l10n.statsLoading,
    ),
  );
}

/// Statistiques illisibles, avec de quoi réessayer.
class StatsFailed extends StatelessWidget {
  const new({required this.onRetry, this.message, super.key});

  /// Ce qui n'a pas pu être lu ; par défaut, les statistiques.
  final String? message;

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: Icons.error_outline,
    message: message ?? context.l10n.statsFailed,
    actionLabel: context.l10n.searchRetryButton,
    onAction: onRetry,
  );
}
