import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/features/auth/domain/auth_state.dart';
import 'package:ytmusic_client/features/auth/presentation/auth_controller.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/player/application/playback_session.dart';
import 'package:ytmusic_client/features/player/application/resume_recorder.dart';
import 'package:ytmusic_client/features/player/domain/resume_point.dart';
import 'package:ytmusic_client/features/player/infrastructure/drift_resume_store.dart';
import 'package:ytmusic_client/features/player/infrastructure/memory_resume_store.dart';
import 'package:ytmusic_client/features/player/presentation/player_providers.dart';

/// Où est gardé le point de reprise : base de l'espace du compte, ou
/// mémoire sans espace (web). Propre à chaque compte : un autre compte ne
/// reprend jamais l'écoute du précédent (US-AUTH-07).
final resumeStoreProvider = Provider<ResumeStore>((ref) {
  ref.watch(
    authStateProvider.select(
      (state) => state is Authenticated ? state.account.id : null,
    ),
  );
  final space = ref.watch(openSpaceProvider);
  // Pendant l'ouverture d'un autre espace, l'ancienne base est fermée.
  if (space.isLoading) return MemoryResumeStore();
  if (space.value case Success(value: final db)) return DriftResumeStore(db);
  return MemoryResumeStore();
});

/// Reprise de la lecture (US-PLAYER-06) : remet la file et la position
/// enregistrées dans la session du compte, puis enregistre l'écoute.
final playbackResumeProvider = Provider<void>((ref) {
  final session = ref.watch(playbackSessionProvider);
  final store = ref.watch(resumeStoreProvider);
  unawaited(_restore(session, store));
  final recorder = ResumeRecorder(session, store);
  ref.onDispose(() => unawaited(recorder.dispose()));
});

Future<void> _restore(PlaybackSession session, ResumeStore store) async {
  final point = await store.load();
  if (point != null) session.restore(point);
}
