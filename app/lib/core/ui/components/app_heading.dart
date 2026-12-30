import 'package:material_ui/material_ui.dart';

/// Titre pour les lecteurs d'écran, avec son niveau (RGAA 9.1) : 1 pour la
/// page, 2 pour ses parties. Seul endroit où un titre se déclare : sans
/// niveau, le web les met tous au même rang.
class AppHeading extends StatelessWidget {
  const new({required this.child, this.level = 2, super.key});

  final int level;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, headingLevel: level, child: child);
}

/// Titre de la page, dans la barre du haut.
class PageHeading extends StatelessWidget {
  const new(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) =>
      AppHeading(level: 1, child: Text(title));
}
