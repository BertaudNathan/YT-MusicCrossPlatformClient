import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/components/choice_bar.dart';
import 'package:ytmusic_client/core/ui/components/state_message.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/auth/presentation/space_providers.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/presentation/listen_tile.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_erasure.dart';
import 'package:ytmusic_client/features/stats/presentation/stats_providers.dart';
import 'package:ytmusic_client/features/stats/presentation/stats_states.dart';

/// Écoutes enregistrées, année par année, pour les relire et en supprimer
/// une ou une année (US-PRIVACY-04). Lues sur l'appareil, aussi sans réseau.
class ListeningHistoryPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ListeningHistoryPage> createState() =>
      _ListeningHistoryPageState();
}

class _ListeningHistoryPageState extends ConsumerState<ListeningHistoryPage> {
  /// Année choisie ; `null` : celle en cours.
  int? _chosen;

  @override
  Widget build(BuildContext context) {
    final years = ref.watch(statsYearsProvider);
    final year = _yearOf(years.value);
    final listens = year == null ? null : ref.watch(listensProvider(year));
    final failed = years.hasError || (listens?.hasError ?? false);
    return Scaffold(
      appBar: AppBar(
        title: PageHeading(context.l10n.listeningHistoryTitle),
        actions: [
          if (year != null && (listens?.value?.isNotEmpty ?? false))
            _DeleteYearButton(year),
        ],
      ),
      body: SafeArea(
        child: failed
            ? StatsFailed(
                message: context.l10n.listeningHistoryFailed,
                onRetry: _retry,
              )
            : _content(years.value, year, listens?.value),
      ),
    );
  }

  /// L'année choisie peut avoir été supprimée entre-temps.
  int? _yearOf(StatsYears? years) =>
      (years?.all.contains(_chosen) ?? false) ? _chosen : years?.current;

  void _retry() {
    ref
      ..invalidate(statsYearsProvider)
      ..invalidate(listensProvider);
  }

  Widget _content(StatsYears? years, int? year, List<ListeningEvent>? listens) {
    final opening = ref.watch(openSpaceProvider).isLoading;
    if (opening || years == null || year == null || listens == null) {
      return StatsLoading(label: context.l10n.listeningHistoryLoading);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (years.all.length > 1)
          ChoiceBar<int>(
            label: context.l10n.statsYearChoice,
            choices: years.all,
            labelOf: (year) => '$year',
            selected: year,
            onSelected: (year) => setState(() => _chosen = year),
          ),
        Expanded(child: _Listens(listens)),
      ],
    );
  }
}

class _Listens extends StatelessWidget {
  const new(this.listens);

  final List<ListeningEvent> listens;

  @override
  Widget build(BuildContext context) => listens.isEmpty
      ? StateMessage(
          icon: Icons.history,
          message: context.l10n.listeningHistoryEmpty,
        )
      : ListView.builder(
          itemCount: listens.length,
          itemBuilder: (context, index) =>
              ListenTile(listens[index], key: ValueKey(listens[index].id)),
        );
}

class _DeleteYearButton extends ConsumerWidget {
  const new(this.year);

  final int year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppIconButton(
      icon: Icons.delete_sweep_outlined,
      label: l10n.listeningDeleteYear('$year'),
      onPressed: () => unawaited(
        confirmErasure(
          context,
          ref,
          ListensOfYear(year),
          title: l10n.listeningDeleteYear('$year'),
          message: l10n.listeningDeleteYearMessage('$year'),
          done: l10n.listeningYearDeleted('$year'),
        ),
      ),
    );
  }
}
