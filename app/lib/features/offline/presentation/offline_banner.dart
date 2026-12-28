import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/connectivity.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/offline/presentation/connectivity_providers.dart';

/// Bandeau « Hors connexion » (US-OFFLINE-05), au-dessus du mini-lecteur
/// tant que le serveur est hors d'atteinte : icône et texte, jamais la
/// couleur seule. Chaque changement est annoncé au lecteur d'écran.
class OfflineBanner extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(connectivityStatusProvider, (previous, next) {
      final was = previous?.value;
      final now = next.value;
      if (now == null || now == was) return;
      // Au lancement, seul « hors connexion » mérite d'être annoncé.
      if (was == null && now == ConnectivityStatus.online) return;
      _announce(context, now);
    });
    final offline =
        ref.watch(connectivityStatusProvider).value ==
        ConnectivityStatus.offline;
    return offline ? const _Banner() : const SizedBox.shrink();
  }

  static void _announce(BuildContext context, ConnectivityStatus status) {
    final l10n = context.l10n;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        status == ConnectivityStatus.offline
            ? l10n.offlineBanner
            : l10n.offlineBackOnline,
        Directionality.of(context),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.inverseSurface,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSizes.spaceMd,
            vertical: AppSizes.spaceSm,
          ),
          child: Row(
            children: [
              Icon(Icons.cloud_off, color: colors.onInverseSurface),
              const SizedBox(width: AppSizes.spaceSm),
              Expanded(
                child: Text(
                  context.l10n.offlineBanner,
                  style: TextStyle(color: colors.onInverseSurface),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
