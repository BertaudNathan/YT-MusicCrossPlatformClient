import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/presentation/lyrics_providers.dart';
import 'package:ytmusic_client/features/lyrics/presentation/lyrics_text.dart';
import 'package:ytmusic_client/features/lyrics/presentation/synced_lyrics.dart';
import 'package:ytmusic_client/features/settings/presentation/lyrics_follow_controller.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Paroles du titre en cours (US-LYRICS-01), dans le panneau du lecteur plein
/// écran : attente annoncée, raison de l'absence, ou texte et source.
class LyricsPanel extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = currentLyricsProvider(
      Localizations.localeOf(context).languageCode,
    );
    final current = ref.watch(provider);
    // Jamais les paroles du titre d'avant, ni l'échec qu'on réessaie.
    if (current.isLoading) {
      return Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.lyricsLoading),
      );
    }
    void retry() => ref.invalidate(provider);
    return switch (current) {
      AsyncData(value: null) => StateMessage(
        icon: Icons.lyrics_outlined,
        message: l10n.queueEmpty,
      ),
      AsyncData(value: Success(value: final lyrics)) =>
        // Un nouveau texte se lit depuis le début.
        lyrics.timed
            ? SyncedLyrics(lyrics, key: ObjectKey(lyrics))
            : LyricsText(lyrics, key: ObjectKey(lyrics)),
      AsyncData(value: Err(:final failure)) => _Missing(failure, retry),
      _ => _Missing(LyricsFailure.unexpected, retry),
    };
  }
}

/// « Suivre la musique », pour des paroles minutées seulement (US-LYRICS-02) ;
/// l'état est annoncé « sélectionné ».
class LyricsFollowButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = Localizations.localeOf(context).languageCode;
    final current = ref.watch(currentLyricsProvider(language));
    final timed = switch (current) {
      AsyncData(value: Success(value: final lyrics)) => lyrics.timed,
      _ => false,
    };
    if (!timed) return const SizedBox.shrink();
    final on = ref.watch(lyricsFollowProvider);
    return IconButton(
      isSelected: on,
      icon: const Icon(Icons.sync_disabled),
      selectedIcon: const Icon(Icons.sync),
      tooltip: context.l10n.lyricsFollow,
      onPressed: () =>
          unawaited(ref.read(lyricsFollowProvider.notifier).choose(on: !on)),
    );
  }
}

class _Missing extends StatelessWidget {
  const new(this.failure, this.onRetry);

  final LyricsFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canRetry = failure != LyricsFailure.none;
    return StateMessage(
      icon: switch (failure) {
        LyricsFailure.none => Icons.lyrics_outlined,
        LyricsFailure.offline => Icons.cloud_off,
        _ => Icons.error_outline,
      },
      message: _messageOf(failure, l10n),
      actionLabel: canRetry ? l10n.searchRetryButton : null,
      onAction: canRetry ? onRetry : null,
    );
  }
}

String _messageOf(LyricsFailure failure, AppLocalizations l10n) =>
    switch (failure) {
      LyricsFailure.none => l10n.lyricsNone,
      LyricsFailure.offline => l10n.lyricsOffline,
      LyricsFailure.unavailable => l10n.searchFailureUnavailable,
      LyricsFailure.signedOut => l10n.lyricsSignedOut,
      _ => l10n.lyricsUnexpected,
    };
