/// Ouverture des bases d'espaces selon la plateforme (ADR 0006).
library;

export 'platform_space_database_opener_web.dart'
    if (dart.library.io) 'platform_space_database_opener_io.dart';
