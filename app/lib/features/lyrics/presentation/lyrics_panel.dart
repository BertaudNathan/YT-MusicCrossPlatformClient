import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics.dart';
import 'package:ytmusic_client/features/lyrics/domain/lyrics_failure.dart';
import 'package:ytmusic_client/features/lyrics/presentation/lyrics_providers.dart';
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
      AsyncData(value: Success(value: final lyrics)) => _LyricsText(
        lyrics,
        // Un nouveau texte se lit depuis le début.
        key: ObjectKey(lyrics),
      ),
      AsyncData(value: Err(:final failure)) => _Missing(failure, retry),
      _ => _Missing(LyricsFailure.unexpected, retry),
    };
  }
}

class _LyricsText extends StatelessWidget {
  const new(this.lyrics, {super.key});

  final Lyrics lyrics;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    primary: false,
    // Atteint au clavier, le texte défile avec ses touches (WCAG 2.1.1).
    child: Focus(
      // Le lecteur d'écran lit ligne par ligne.
      child: Semantics(
        explicitChildNodes: true,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSizes.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSizes.spaceSm,
            children: [
              for (final line in lyrics.lines) _line(context, line),
              if (lyrics.source case final source?) _source(context, source),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _line(BuildContext context, String line) => line.isEmpty
      ? const SizedBox(height: AppSizes.spaceMd)
      : Text(line, style: Theme.of(context).textTheme.titleMedium);

  Widget _source(BuildContext context, String source) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSizes.spaceMd),
      child: Text(
        source,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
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
