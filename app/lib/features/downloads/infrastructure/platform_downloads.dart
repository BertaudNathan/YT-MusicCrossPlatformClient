/// Téléchargements de la plateforme : en arrière-plan et chiffrés, ou aucun
/// sur le web (ADR 0028).
library;

export 'platform_downloads_web.dart'
    if (dart.library.io) 'platform_downloads_io.dart';
