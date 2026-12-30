import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_button.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/search/domain/search_query.dart';

/// Recherches récentes : une touche la relance, chacune s'efface, ou toutes.
class RecentSearchList extends StatelessWidget {
  const new({
    required this.searches,
    required this.onSearch,
    required this.onForget,
    required this.onClear,
    super.key,
  });

  final List<SearchQuery> searches;
  final ValueChanged<SearchQuery> onSearch;
  final ValueChanged<SearchQuery> onForget;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (searches.isEmpty) {
      return StateMessage(
        icon: Icons.search,
        message: context.l10n.searchRecentEmpty,
      );
    }
    return ListView(
      children: [
        _RecentHeader(onClear: onClear),
        for (final query in searches)
          _RecentTile(
            query: query,
            onSearch: () => onSearch(query),
            onForget: () => onForget(query),
          ),
      ],
    );
  }
}

class _RecentHeader extends StatelessWidget {
  const new({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSizes.spaceMd,
      ),
      child: Row(
        children: [
          Expanded(
            child: AppHeading(
              child: Text(
                l10n.searchRecentTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          AppButton(
            label: l10n.searchRecentClearButton,
            onPressed: onClear,
            variant: AppButtonVariant.text,
          ),
        ],
      ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  const new({
    required this.query,
    required this.onSearch,
    required this.onForget,
  });

  final SearchQuery query;
  final VoidCallback onSearch;
  final VoidCallback onForget;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const ExcludeSemantics(child: Icon(Icons.history)),
      title: Text(query.text),
      onTap: onSearch,
      trailing: AppIconButton(
        icon: Icons.close,
        label: context.l10n.searchRecentForgetButton(query.text),
        onPressed: onForget,
      ),
    );
  }
}
