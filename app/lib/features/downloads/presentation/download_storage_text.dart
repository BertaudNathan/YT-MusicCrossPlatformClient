import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/byte_size.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_providers.dart';
import 'package:ytmusic_client/features/settings/presentation/download_settings_controller.dart';

/// Octets occupés par les téléchargements du compte, mesurés à chaque
/// changement ; `null` tant qu'ils ne sont pas ouverts.
final FutureProvider<int?> downloadStorageUsedProvider = FutureProvider<int?>((
  ref,
) async {
  ref.watch(downloadsProvider);
  return await ref.watch(downloadManagerProvider).value?.storage.used();
});

/// « 1,2 Go utilisés sur 5 Go » (US-OFFLINE-04).
class DownloadStorageText extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final used = ref.watch(downloadStorageUsedProvider).value;
    if (used == null) return const SizedBox.shrink();
    final limit = ref.watch(
      downloadSettingsProvider.select((settings) => settings.quota.bytes),
    );
    final size = formatByteSize(l10n, used);
    return Text(
      limit == null
          ? l10n.downloadStorageUsed(size)
          : l10n.downloadStorageUsedOf(size, formatByteSize(l10n, limit)),
    );
  }
}
