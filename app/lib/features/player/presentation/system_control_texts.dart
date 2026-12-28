import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/features/player/infrastructure/audio_service_controls.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Textes des contrôles du système dans la langue de l'appareil
/// ([preferred], par ordre de préférence), l'anglais à défaut. Ils sont
/// fixés au lancement : les contrôles existent avant l'interface.
SystemControlTexts systemControlTextsFor(List<Locale> preferred) {
  final l10n = lookupAppLocalizations(
    basicLocaleListResolution(preferred, AppLocalizations.supportedLocales),
  );
  return (
    previous: l10n.playerPreviousButton,
    play: l10n.playerPlayButton,
    pause: l10n.playerPauseButton,
    next: l10n.playerNextButton,
    like: l10n.playerLikeButton,
    shuffle: l10n.queueShuffleLabel,
    channel: l10n.playerNotificationChannel,
  );
}
