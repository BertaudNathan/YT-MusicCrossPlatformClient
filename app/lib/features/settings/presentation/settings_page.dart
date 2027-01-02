import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/auth/presentation/other_spaces_section.dart';
import 'package:ytmusic_client/features/downloads/presentation/download_settings_section.dart';
import 'package:ytmusic_client/features/settings/domain/app_locale.dart';
import 'package:ytmusic_client/features/settings/domain/display_settings.dart';
import 'package:ytmusic_client/features/settings/presentation/audio_quality_section.dart';
import 'package:ytmusic_client/features/settings/presentation/continue_with_radio_controller.dart';
import 'package:ytmusic_client/features/settings/presentation/display_settings_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_settings_section.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Réglages de l'appareil : affichage (US-SETTINGS-01 à 03), suite de la
/// file (US-QUEUE-05), qualité audio (US-PLAYER-05) et téléchargements
/// (US-OFFLINE-03), pour tous les comptes ; données des autres sessions
/// (US-PRIVACY-07) ; historique d'écoute (US-PRIVACY-02), pour le compte
/// connecté. Chaque choix s'applique tout de suite.
class SettingsPage extends StatelessWidget {
  const new({
    required this.onOpenStats,
    required this.onOpenHistory,
    super.key,
  });

  /// Ouvre les statistiques d'écoute, accessibles seulement d'ici.
  final VoidCallback onOpenStats;

  /// Ouvre la liste des écoutes enregistrées.
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: PageHeading(l10n.settingsTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxReadingWidth,
            ),
            child: ListView(
              children: [
                SectionHeader(l10n.settingsLanguageTitle),
                const _LanguageChoices(),
                SectionHeader(l10n.settingsThemeTitle),
                const _ThemeChoices(),
                const Divider(),
                const _MotionSwitch(),
                const _RadioSwitch(),
                const AudioQualitySection(),
                const DownloadSettingsSection(),
                const OtherSpacesSection(),
                ListeningSettingsSection(onOpenHistory: onOpenHistory),
                _StatsButton(onPressed: onOpenStats),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatsButton extends StatelessWidget {
  const new({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
    child: AppButton(
      icon: Icons.bar_chart,
      label: context.l10n.settingsOpenStats,
      onPressed: onPressed,
      variant: AppButtonVariant.secondary,
    ),
  );
}

/// Langue du système, ou l'une des langues de l'app, chacune écrite dans
/// sa propre langue (i18n.md) : une langue ajoutée par un fichier ARB y
/// apparaît seule.
class _LanguageChoices extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(displaySettingsProvider.select((s) => s.language));
    final controller = ref.read(displaySettingsProvider.notifier);
    return RadioGroup<AppLocale?>(
      groupValue: chosen,
      onChanged: controller.chooseLanguage,
      child: Column(
        children: [
          RadioListTile<AppLocale?>(
            value: null,
            title: Text(context.l10n.settingsLanguageSystem),
          ),
          for (final locale in AppLocalizations.supportedLocales)
            RadioListTile<AppLocale?>(
              value: AppLocale.of(locale.languageCode, locale.countryCode),
              title: Text(
                lookupAppLocalizations(locale).languageNativeName,
                locale: locale,
              ),
            ),
        ],
      ),
    );
  }
}

class _ThemeChoices extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(displaySettingsProvider.notifier);
    return RadioGroup<ThemeChoice>(
      groupValue: ref.watch(displaySettingsProvider.select((s) => s.theme)),
      onChanged: (choice) {
        if (choice != null) unawaited(controller.chooseTheme(choice));
      },
      child: Column(
        children: [
          for (final (choice, label) in [
            (ThemeChoice.system, l10n.settingsThemeSystem),
            (ThemeChoice.light, l10n.settingsThemeLight),
            (ThemeChoice.dark, l10n.settingsThemeDark),
            (ThemeChoice.highContrast, l10n.settingsThemeHighContrast),
          ])
            RadioListTile<ThemeChoice>(value: choice, title: Text(label)),
        ],
      ),
    );
  }
}

/// La file finie, continuer avec une radio (US-QUEUE-05).
class _RadioSwitch extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchListTile(
    value: ref.watch(continueWithRadioProvider),
    onChanged: (on) =>
        unawaited(ref.read(continueWithRadioProvider.notifier).choose(on: on)),
    title: Text(context.l10n.settingsContinueWithRadio),
    subtitle: Text(context.l10n.settingsContinueWithRadioDetail),
  );
}

class _MotionSwitch extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchListTile(
    value: ref.watch(displaySettingsProvider.select((s) => s.reduceMotion)),
    onChanged: (reduce) => unawaited(
      ref.read(displaySettingsProvider.notifier).reduceMotion(reduce: reduce),
    ),
    title: Text(context.l10n.settingsReduceMotion),
    subtitle: Text(context.l10n.settingsReduceMotionDetail),
  );
}
