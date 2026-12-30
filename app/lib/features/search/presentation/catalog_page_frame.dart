import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/result.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_failure.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Page album ou artiste selon son chargement : attente annoncée, message
/// d'échec (avec « Réessayer » sauf pour une page introuvable), ou contenu.
class CatalogPageFrame<P> extends StatelessWidget {
  const new({
    required this.page,
    required this.titleOf,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  final AsyncValue<Result<P, SearchFailure>> page;

  /// Titre de la barre, une fois la page chargée.
  final String Function(P page) titleOf;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, P page) builder;

  @override
  Widget build(BuildContext context) {
    final loaded = switch (page) {
      AsyncData(value: Success(:final value)) => value,
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(
        title: loaded == null ? null : PageHeading(titleOf(loaded)),
      ),
      body: SafeArea(child: _body(context, loaded)),
    );
  }

  Widget _body(BuildContext context, P? loaded) {
    if (loaded != null) return builder(context, loaded);
    return switch (page) {
      AsyncData(value: Err(:final failure)) => _Failed(failure, onRetry),
      AsyncError() => _Failed(SearchFailure.unexpected, onRetry),
      _ => Center(
        child: CircularProgressIndicator(
          semanticsLabel: context.l10n.catalogPageLoading,
        ),
      ),
    };
  }
}

/// Page sans contenu possible : adresse invalide.
class MissingCatalogPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: const SafeArea(child: _Failed(SearchFailure.notFound, null)),
  );
}

class _Failed extends StatelessWidget {
  const new(this.failure, this.onRetry);

  final SearchFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canRetry = failure != SearchFailure.notFound;
    return StateMessage(
      icon: switch (failure) {
        SearchFailure.offline => Icons.cloud_off,
        SearchFailure.notFound => Icons.search_off,
        _ => Icons.error_outline,
      },
      message: _messageOf(failure, l10n),
      actionLabel: canRetry ? l10n.searchRetryButton : null,
      onAction: canRetry ? onRetry : null,
    );
  }
}

String _messageOf(SearchFailure failure, AppLocalizations l10n) =>
    switch (failure) {
      SearchFailure.offline => l10n.catalogPageOffline,
      SearchFailure.unavailable => l10n.searchFailureUnavailable,
      SearchFailure.signedOut => l10n.catalogPageSignedOut,
      SearchFailure.notFound => l10n.catalogPageNotFound,
      _ => l10n.catalogPageUnexpected,
    };

/// Largeur de lecture des pages du catalogue.
Widget readableWidth(Widget child) => Center(
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
    child: child,
  ),
);
