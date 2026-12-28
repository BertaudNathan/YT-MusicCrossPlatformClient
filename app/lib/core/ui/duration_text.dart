import 'package:intl/intl.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Durée ou position dans un titre, en minutes et secondes (« 5:38 »),
/// chiffres selon la langue.
String durationText(Duration duration, AppLocalizations l10n) {
  final minutes = NumberFormat('0', l10n.localeName);
  final seconds = NumberFormat('00', l10n.localeName);
  return l10n.durationMinutesSeconds(
    minutes.format(duration.inMinutes),
    seconds.format(duration.inSeconds % 60),
  );
}
