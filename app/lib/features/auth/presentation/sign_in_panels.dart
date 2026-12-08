import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/auth/domain/device_authorization.dart';
import 'package:ytmusic_client/features/auth/domain/sign_in_failure.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/sign_in_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/sign_in_failure_message.dart';

/// Pendant la demande du code.
class SignInLoadingPanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return CircularProgressIndicator(
      semanticsLabel: context.l10n.signInLoadingLabel,
    );
  }
}

/// Code à saisir sur la page Google, avec les actions associées.
class SignInCodePanel extends ConsumerWidget {
  const new({required this.authorization, super.key});

  final DeviceAuthorization authorization;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final uri = authorization.verificationUri;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.signInInstructions('${uri.host}${uri.path}'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        _UserCode(authorization: authorization),
        const SizedBox(height: AppSizes.spaceSm),
        _Expiry(expiresAt: authorization.expiresAt),
        const SizedBox(height: AppSizes.spaceLg),
        _CodeActions(authorization: authorization),
        const SizedBox(height: AppSizes.spaceLg),
        const _WaitingIndicator(),
      ],
    );
  }
}

class _UserCode extends StatelessWidget {
  const new({required this.authorization});

  final DeviceAuthorization authorization;

  @override
  Widget build(BuildContext context) {
    // Le lecteur d'écran épelle le code caractère par caractère (auth.md).
    return Semantics(
      label: context.l10n.signInCodeSemantics(authorization.spokenUserCode),
      child: ExcludeSemantics(
        child: SelectableText(
          authorization.userCode,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall,
        ),
      ),
    );
  }
}

class _Expiry extends StatelessWidget {
  const new({required this.expiresAt});

  final DateTime expiresAt;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final time = DateFormat.Hm(locale).format(expiresAt.toLocal());
    return Text(
      context.l10n.signInCodeExpiresAt(time),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }
}

class _CodeActions extends ConsumerWidget {
  const new({required this.authorization});

  final DeviceAuthorization authorization;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSizes.spaceSm,
      runSpacing: AppSizes.spaceSm,
      children: [
        AppButton(
          label: l10n.signInOpenGoogleButton,
          onPressed: () => unawaited(
            ref.read(urlOpenerProvider)(authorization.verificationUri),
          ),
        ),
        AppButton(
          label: l10n.signInCopyCodeButton,
          variant: AppButtonVariant.secondary,
          onPressed: () => unawaited(_copy(context, authorization.userCode)),
        ),
        const _NewCodeButton(variant: AppButtonVariant.secondary),
      ],
    );
  }

  Future<void> _copy(BuildContext context, String code) async {
    final copied = context.l10n.signInCodeCopied;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }
}

class _WaitingIndicator extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox.square(
            dimension: AppSizes.spaceLg,
            child: ExcludeSemantics(child: CircularProgressIndicator()),
          ),
          const SizedBox(width: AppSizes.spaceSm),
          Flexible(child: Text(context.l10n.signInWaiting)),
        ],
      ),
    );
  }
}

/// Connexion interrompue : explication et nouveau code.
class SignInFailurePanel extends StatelessWidget {
  const new({required this.failure, super.key});

  final SignInFailure failure;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            signInFailureMessage(context.l10n, failure),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: AppSizes.spaceLg),
        const _NewCodeButton(variant: AppButtonVariant.primary),
      ],
    );
  }
}

class _NewCodeButton extends ConsumerWidget {
  const new({required this.variant});

  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppButton(
      label: context.l10n.signInNewCodeButton,
      variant: variant,
      onPressed: () => ref.read(signInControllerProvider.notifier).restart(),
    );
  }
}
