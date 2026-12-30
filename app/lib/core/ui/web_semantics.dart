import 'package:flutter/semantics.dart';

/// Sur le web, ouvre l'arbre d'accessibilité dès le démarrage et le garde
/// ouvert. Sans cela, Flutter attend que l'on active un bouton caché, et un
/// lecteur d'écran trouve une page vide. Ailleurs (`null`), le système le
/// demande lui-même.
SemanticsHandle? keepWebSemantics(
  SemanticsBinding binding, {
  required bool isWeb,
}) => isWeb ? binding.ensureSemantics() : null;
