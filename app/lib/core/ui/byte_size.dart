import 'package:intl/intl.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Taille lisible, en unités décimales (1 ko = 1 000 octets) comme les
/// réglages de stockage d'Android et de macOS : « 12,5 Mo ».
String formatByteSize(AppLocalizations l10n, int bytes) {
  final number = NumberFormat('#,##0.#', l10n.localeName);
  // Arrondir avant de choisir l'unité évite « 1 000 ko ».
  String size(num unit) => number.format(bytes / unit);
  return switch (bytes) {
    < 1000 => l10n.byteSizeBytes(number.format(bytes)),
    < 999950 => l10n.byteSizeKilobytes(size(1e3)),
    < 999950000 => l10n.byteSizeMegabytes(size(1e6)),
    _ => l10n.byteSizeGigabytes(size(1e9)),
  };
}
