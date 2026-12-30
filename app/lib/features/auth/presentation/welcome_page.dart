import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';

/// Écran public d'accueil : point d'entrée unique vers la connexion
/// (connexion obligatoire, voir docs/conventions/auth.md).
class WelcomePage extends StatelessWidget {
  const new({
    required this.onSignIn,
    this.expiredAccountName,
    this.footer,
    super.key,
  });

  final VoidCallback onSignIn;

  /// Nom du compte dont la session a expiré : un message invite alors à se
  /// reconnecter, sans rien perdre (US-AUTH-06).
  final String? expiredAccountName;

  /// Liens sous le bouton de connexion (pages légales, US-PRIVACY-06).
  final Widget? footer;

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _WelcomeContent(
                    onSignIn: onSignIn,
                    expiredAccountName: expiredAccountName,
                  ),
                  if (footer case final footer?) ...[
                    const SizedBox(height: AppSizes.spaceLg),
                    footer,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeContent extends StatelessWidget {
  const new({required this.onSignIn, required this.expiredAccountName});

  final VoidCallback onSignIn;
  final String? expiredAccountName;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppHeading(
          level: 1,
          child: Text(context.l10n.appTitle, style: textTheme.headlineMedium),
        ),
        const SizedBox(height: AppSizes.spaceMd),
        Text(
          context.l10n.welcomeTagline,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        ),
        if (expiredAccountName case final name?) ...[
          const SizedBox(height: AppSizes.spaceLg),
          Text(
            context.l10n.welcomeSessionExpired(name),
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge,
          ),
        ],
        const SizedBox(height: AppSizes.spaceXl),
        AppButton(label: context.l10n.welcomeSignInButton, onPressed: onSignIn),
      ],
    );
  }
}
