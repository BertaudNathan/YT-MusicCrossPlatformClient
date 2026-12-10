/// Espaces de compte selon la plateforme : bases chiffrées et fichiers
/// (ADR 0006).
library;

export 'platform_spaces_web.dart'
    if (dart.library.io) 'platform_spaces_io.dart';
