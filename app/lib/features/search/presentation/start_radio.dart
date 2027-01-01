import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/adaptive_action_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/search/domain/catalog_id.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/features/search/presentation/radio_launcher.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Lance la radio de [seed], nommé [name] : un message dit qu'elle arrive,
/// ou pourquoi elle ne peut pas être lancée.
Future<void> startRadio(
  BuildContext context,
  WidgetRef ref,
  CatalogId seed,
  String name,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final languageCode = Localizations.localeOf(context).languageCode;
  final coming = messenger.showSnackBar(
    SnackBar(content: Text(l10n.radioStarting(name))),
  );
  final failure = await ref
      .read(radioLauncherProvider)
      .launch(seed, languageCode);
  if (!messenger.mounted) return;
  coming.close();
  if (failure == null) return;
  messenger.showSnackBar(
    SnackBar(content: Text(_messageOf(failure, name, l10n))),
  );
}

String _messageOf(SearchFailure failure, String name, AppLocalizations l10n) =>
    switch (failure) {
      SearchFailure.offline => l10n.radioOffline,
      SearchFailure.notFound => l10n.radioNone(name),
      SearchFailure.unavailable => l10n.searchFailureUnavailable,
      SearchFailure.signedOut => l10n.radioSignedOut,
      _ => l10n.radioUnexpected,
    };

/// « Lancer la radio » de [seed], sur sa page.
class StartRadioButton extends ConsumerWidget {
  const new({required this.seed, required this.name, super.key});

  final CatalogId seed;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AdaptiveActionButton(
    icon: Icons.radio,
    label: context.l10n.radioStart,
    onPressed: () => unawaited(startRadio(context, ref, seed, name)),
  );
}
