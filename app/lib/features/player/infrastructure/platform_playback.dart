/// Lecture selon la plateforme : flux résolus sur l'appareil, ou refus sur le
/// web (ADR 0011).
library;

export 'platform_playback_web.dart'
    if (dart.library.io) 'platform_playback_io.dart';
