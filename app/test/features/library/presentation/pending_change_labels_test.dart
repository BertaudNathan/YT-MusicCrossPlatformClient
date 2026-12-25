import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/domain/pending_change.dart';
import 'package:ytmusic_client/features/library/presentation/pending_change_labels.dart';
import 'package:ytmusic_client/l10n/generated/app_localizations.dart';

PendingChange _change(String operation, String payload) => PendingChange(
  id: 'x',
  operation: operation,
  target: '5NV6Rdv1a3I',
  payload: payload,
  createdAt: DateTime.utc(2026, 12, 17),
);

String _rating({required bool liked}) =>
    '{"liked":$liked,"track":{"videoId":"5NV6Rdv1a3I","title":"Get Lucky"}}';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final fr = lookupAppLocalizations(const Locale('fr'));

  test('should describe a like with its track', () {
    final label = pendingChangeLabelOf(
      en,
      _change('track.rating', _rating(liked: true)),
    );

    expect((label.icon, label.text), (Icons.favorite, 'Like “Get Lucky”'));
  });

  test('should describe an unlike, in French too', () {
    final label = pendingChangeLabelOf(
      fr,
      _change('track.rating', _rating(liked: false)),
    );

    expect(label.text, 'Retirer « Get Lucky » des titres aimés');
  });

  test('should say a change it cannot read is unreadable', () {
    expect(
      pendingChangeLabelOf(en, _change('track.rating', '{}')).text,
      "Change that can't be read",
    );
    expect(
      pendingChangeLabelOf(en, _change('other', _rating(liked: true))).text,
      "Change that can't be read",
    );
  });

  test('should describe a playlist creation with its name', () {
    const payload =
        '{"title":"Road trip","description":"","visibility":"private"}';

    final label = pendingChangeLabelOf(fr, _change('playlist.create', payload));

    expect(
      (label.icon, label.text),
      (Icons.playlist_add, 'Créer la playlist « Road trip »'),
    );
  });

  test('should describe a playlist update and deletion with its name', () {
    const update =
        '{"title":"Road trip","description":"","visibility":"private"}';

    final updated = pendingChangeLabelOf(
      fr,
      _change('playlist.update', update),
    );
    final deleted = pendingChangeLabelOf(
      en,
      _change('playlist.delete', '{"title":"Road trip"}'),
    );

    expect(
      (updated.icon, updated.text),
      (Icons.edit_outlined, 'Modifier la playlist « Road trip »'),
    );
    expect(
      (deleted.icon, deleted.text),
      (Icons.playlist_remove, 'Delete the playlist “Road trip”'),
    );
  });

  test('should describe an added track with its playlist', () {
    final change = PendingChange(
      id: 'x',
      operation: 'playlist.add',
      target: 'PLparty/dQw4w9WgXcQ',
      payload:
          '{"playlist":"Soirée",'
          '"track":{"videoId":"dQw4w9WgXcQ","title":"Never"}}',
      createdAt: DateTime.utc(2026, 12, 25),
    );

    final label = pendingChangeLabelOf(fr, change);

    expect(
      (label.icon, label.text),
      (Icons.playlist_add, 'Ajouter « Never » à « Soirée »'),
    );
  });

  for (final (operation, detail, icon, text) in [
    (
      'playlist.remove',
      '"keep":0',
      Icons.remove_circle_outline,
      'Retirer « Never » de « Soirée »',
    ),
    (
      'playlist.move',
      '"after":null',
      Icons.swap_vert,
      'Déplacer « Never » dans « Soirée »',
    ),
  ]) {
    test('should describe $operation with its playlist', () {
      final change = PendingChange(
        id: 'x',
        operation: operation,
        target: 'PLparty/dQw4w9WgXcQ',
        payload:
            '{"playlist":"Soirée", '
            '"track":{"videoId":"dQw4w9WgXcQ","title":"Never"}, $detail}',
        createdAt: DateTime.utc(2026, 12, 25),
      );

      final label = pendingChangeLabelOf(fr, change);

      expect((label.icon, label.text), (icon, text));
    });
  }
}
