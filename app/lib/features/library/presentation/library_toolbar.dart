import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/clear_text_button.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/core/ui/tokens/app_sizes.dart';
import 'package:ytmusic_client/features/library/domain/library_arrangement.dart';
import 'package:ytmusic_client/features/library/presentation/library_arrangement_providers.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

/// Au-dessus des onglets de la bibliothèque (US-LIBRARY-04) : le filtre,
/// commun aux onglets, et le tri de l'onglet affiché.
class LibraryToolbar extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final tabs = DefaultTabController.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSizes.spaceMd,
        AppSizes.spaceSm,
        AppSizes.spaceSm,
        AppSizes.spaceSm,
      ),
      child: Row(
        spacing: AppSizes.spaceSm,
        children: [
          const Expanded(child: _FilterField()),
          ListenableBuilder(
            listenable: tabs,
            builder: (context, _) =>
                _SortButton(tab: LibraryTab.values[tabs.index]),
          ),
        ],
      ),
    );
  }
}

class _FilterField extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_FilterField> createState() => _FilterFieldState();
}

class _FilterFieldState extends ConsumerState<_FilterField> {
  late final _text = TextEditingController(
    text: ref.read(libraryQueryProvider),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onChanged = ref.read(libraryQueryProvider.notifier).set;
    return TextField(
      controller: _text,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: context.l10n.libraryFilterLabel,
        prefixIcon: const ExcludeSemantics(child: Icon(Icons.filter_list)),
        suffixIcon: ClearTextButton(text: _text, onCleared: onChanged),
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }
}

/// Bouton « Trier », qui dit l'ordre en cours et propose ceux de [tab].
class _SortButton extends ConsumerWidget {
  const new({required this.tab});

  final LibraryTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = ref.watch(libraryOrderProvider(tab));
    return PopupMenuButton<LibraryOrder>(
      tooltip: l10n.librarySortButton(libraryOrderLabel(l10n, current)),
      icon: const Icon(Icons.sort),
      onSelected: ref.read(libraryOrderProvider(tab).notifier).choose,
      itemBuilder: (context) => [
        for (final order in tab.orders)
          CheckedPopupMenuItem(
            value: order,
            checked: order == current,
            child: Text(libraryOrderLabel(l10n, order)),
          ),
      ],
    );
  }
}

/// Nom de l'ordre [order].
String libraryOrderLabel(AppLocalizations l10n, LibraryOrder order) =>
    switch (order) {
      LibraryOrder.recent => l10n.librarySortRecent,
      LibraryOrder.title => l10n.librarySortTitle,
      LibraryOrder.creator => l10n.librarySortCreator,
    };

/// Onglet dont le filtre [arrangement] cache tout.
class LibraryNoMatch extends StatelessWidget {
  const new({required this.arrangement, super.key});

  final LibraryArrangement arrangement;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: Icons.filter_list_off,
    message: context.l10n.libraryNoMatch(arrangement.query.trim()),
  );
}
