import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_providers.dart';
import 'package:ytmusic_client/features/auth/presentation/sign_in_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/sign_in_panels.dart';

/// Écran de connexion par code (US-AUTH-01) : affiche le code, ouvre la page
/// Google dans le navigateur du système et attend la validation. Une fois
/// connecté, la garde du routeur quitte cet écran.
class SignInPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  @override
  void initState() {
    super.initState();
    // Ouvre la page Google dès qu'un nouveau code est affiché (auth.md).
    ref.listenManual(signInControllerProvider, (previous, next) {
      if (next is SignInWaiting && previous is! SignInWaiting) {
        unawaited(
          Clipboard.setData(ClipboardData(text: next.authorization.userCode)),
        );
        unawaited(
          ref.read(urlOpenerProvider)(next.authorization.verificationUri),
        );
      }
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signInControllerProvider);
    return Scaffold(
      appBar: AppBar(title: PageHeading(context.l10n.signInTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSizes.spaceLg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              child: switch (state) {
                SignInLoading() => const SignInLoadingPanel(),
                SignInWaiting(:final authorization) => SignInCodePanel(
                  authorization: authorization,
                ),
                SignInFailed(:final failure) => SignInFailurePanel(
                  failure: failure,
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
