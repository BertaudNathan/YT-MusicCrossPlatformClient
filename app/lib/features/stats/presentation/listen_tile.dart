import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_icon_button.dart';
import 'package:ytmusic_client/core/ui/l10n_extension.dart';
import 'package:ytmusic_client/features/stats/domain/listening_event.dart';
import 'package:ytmusic_client/features/stats/domain/listening_scope.dart';
import 'package:ytmusic_client/features/stats/presentation/listening_erasure.dart';

/// Une écoute : titre, artistes, moment et temps entendu, avec de quoi la
/// supprimer.
class ListenTile extends ConsumerWidget {
  const new(this.listen, {super.key});

  final ListeningEvent listen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artists = listen.track.artists.map((artist) => artist.name);
    final heard = context.l10n.statsArtistMinutes(listen.listened.inMinutes);
    return ListTile(
      title: Text(listen.track.title),
      subtitle: Text(
        [
          if (artists.isNotEmpty) artists.join(', '),
          '${_moment(context)} · $heard',
        ].join('\n'),
      ),
      trailing: AppIconButton(
        icon: Icons.delete_outline,
        label: context.l10n.listeningDeleteOne,
        onPressed: () => unawaited(_delete(context, ref)),
      ),
    );
  }

  /// Date et heure là où l'écoute a commencé.
  String _moment(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final local = listen.startedAt.toUtc().add(listen.utcOffset);
    return DateFormat.yMMMd(locale).add_Hm().format(local);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return confirmErasure(
      context,
      ref,
      OneListen(listen.id),
      title: l10n.listeningDeleteOneTitle,
      message: l10n.listeningDeleteOneMessage(
        listen.track.title,
        _moment(context),
      ),
      done: l10n.listeningOneDeleted,
    );
  }
}
