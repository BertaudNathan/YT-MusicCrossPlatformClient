import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Accès court aux traductions : `context.l10n.appTitle`.
extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
