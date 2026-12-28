import 'package:material_ui/material_ui.dart';

/// Image d'une pochette d'adresse donnée.
typedef ArtworkImageOf = ImageProvider Function(Uri uri);

/// D'où les `ArtworkImage` de l'app tirent leurs pochettes : un cache disque
/// pour les voir hors-ligne (offline.md), posé à la racine de l'app. Sans
/// lui, elles sont téléchargées à chaque fois.
class ArtworkImages extends InheritedWidget {
  const new({required this.imageOf, required super.child, super.key});

  final ArtworkImageOf imageOf;

  /// Source des pochettes au-dessus de [context].
  static ArtworkImageOf of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ArtworkImages>()?.imageOf ??
      _network;

  static ImageProvider _network(Uri uri) => NetworkImage('$uri');

  @override
  bool updateShouldNotify(ArtworkImages oldWidget) =>
      imageOf != oldWidget.imageOf;
}
