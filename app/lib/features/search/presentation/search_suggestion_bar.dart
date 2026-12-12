import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';
import 'package:ytmusic_client/features/search/domain/search_suggestion.dart';

/// Recherches suggérées pendant la saisie (US-SEARCH-02), en une rangée qui
/// défile : les récentes (pictogramme d'historique) puis celles de YouTube
/// Music. Les résultats au fil de la frappe restent visibles dessous.
class SearchSuggestionBar extends StatelessWidget {
  const new({required this.suggestions, required this.onPick, super.key});

  final List<SearchSuggestion> suggestions;

  /// Suggestion touchée : la page la cherche.
  final ValueChanged<SearchQuery> onPick;

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();
    return Semantics(
      container: true,
      label: context.l10n.searchSuggestionsLabel,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSizes.spaceMd,
        ),
        child: Row(
          spacing: AppSizes.spaceSm,
          children: [
            for (final suggestion in suggestions)
              _SuggestionChip(
                suggestion: suggestion,
                onPressed: () => onPick(suggestion.query),
              ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const new({required this.suggestion, required this.onPressed});

  final SearchSuggestion suggestion;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = suggestion.query.text;
    final chip = ActionChip(
      avatar: suggestion.recent ? const Icon(Icons.history) : null,
      label: Text(text),
      onPressed: onPressed,
    );
    if (!suggestion.recent) return chip;
    return Semantics(
      label: context.l10n.searchSuggestionRecent(text),
      excludeSemantics: true,
      button: true,
      onTap: onPressed,
      child: chip,
    );
  }
}
