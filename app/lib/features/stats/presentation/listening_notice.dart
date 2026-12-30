import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/stats/domain/listening_consent.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_consent_controller.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_providers.dart';

/// Informe un nouveau compte de ce qui est gardé sur l'appareil et lui
/// demande s'il veut un historique d'écoute (US-PRIVACY-01), par-dessus la
/// page demandée : elle reste en place dessous et s'affiche après la réponse.
class ListeningNoticeGate extends ConsumerWidget {
  const new({required this.onOpenPolicy, required this.child, super.key});

  /// Ouvre la politique de confidentialité.
  final VoidCallback onOpenPolicy;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asking =
        ref.watch(listeningConsentProvider) == ListeningConsent.unasked;
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: asking,
          child: Offstage(offstage: asking, child: child),
        ),
        if (asking) _Notice(onOpenPolicy: onOpenPolicy),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const new({required this.onOpenPolicy});

  final VoidCallback onOpenPolicy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSizes.spaceLg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              child: _NoticeContent(onOpenPolicy: onOpenPolicy),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoticeContent extends StatelessWidget {
  const new({required this.onOpenPolicy});

  final VoidCallback onOpenPolicy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Part(l10n.listeningNoticeTitle, l10n.listeningNoticeDevice),
        _Part(l10n.listeningNoticeHistoryTitle, l10n.listeningNoticeHistory),
        const _Answers(),
        const SizedBox(height: AppSizes.spaceSm),
        AppButton(
          label: l10n.legalPrivacyTitle,
          onPressed: onOpenPolicy,
          variant: AppButtonVariant.text,
        ),
      ],
    );
  }
}

class _Part extends StatelessWidget {
  const new(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSizes.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppHeading(child: Text(title, style: textTheme.titleLarge)),
          const SizedBox(height: AppSizes.spaceSm),
          Text(body, style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}

/// Deux réponses de même importance : refuser est aussi simple qu'accepter.
class _Answers extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: l10n.listeningNoticeAllow,
          onPressed: () => unawaited(
            _answer(
              context,
              ref.read(listeningConsentProvider.notifier).allow,
              failed: l10n.listeningChoiceNotSaved,
            ),
          ),
          variant: AppButtonVariant.tonal,
        ),
        const SizedBox(height: AppSizes.spaceSm),
        AppButton(
          label: l10n.listeningNoticeRefuse,
          onPressed: () => unawaited(
            _answer(
              context,
              () => ref.read(stopListeningProvider)(erase: true),
              failed: l10n.listeningEraseFailed,
            ),
          ),
          variant: AppButtonVariant.tonal,
        ),
      ],
    );
  }

  Future<void> _answer(
    BuildContext context,
    Future<bool> Function() choose, {
    required String failed,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    if (await choose()) return;
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}
