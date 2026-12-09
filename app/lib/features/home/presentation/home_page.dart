import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Accueil du contenu, réservé aux comptes connectés. Les recommandations et
/// les écoutes récentes arrivent avec l'epic HOME (cahier des charges, 1.1).
class HomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Semantics(
            header: true,
            child: Text(
              context.l10n.homeTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
      ),
    );
  }
}
