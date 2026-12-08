import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';

/// Écran affiché pendant la restauration de la session, pour ne pas montrer
/// la connexion à un utilisateur déjà connecté.
class StartingPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          semanticsLabel: context.l10n.authStartingLabel,
        ),
      ),
    );
  }
}
