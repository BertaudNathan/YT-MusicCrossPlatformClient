import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/library/domain/library.dart';
import 'package:ytmusic_client/features/library/presentation/rating_providers.dart';

/// « J'aime » d'un titre (US-LIBRARY-02) : annoncé sélectionné quand le titre
/// est aimé ; le toucher l'aime ou ne l'aime plus, tout de suite, même
/// hors-ligne.
class LikeTrackButton extends ConsumerWidget {
  const new({required this.track, super.key});

  final LikedTrack track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liked = ref.watch(likedTrackIdsProvider).contains(track.id);
    return IconButton(
      isSelected: liked,
      icon: const Icon(Icons.favorite_border),
      selectedIcon: const Icon(Icons.favorite),
      tooltip: context.l10n.trackLike,
      onPressed: () => unawaited(rateTrack(ref, track, liked: !liked)),
    );
  }
}
