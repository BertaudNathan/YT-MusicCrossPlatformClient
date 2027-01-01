import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/split_page.dart';
import 'package:ytmusic_client/core/ui/components/tile_columns.dart';

import 'component_harness.dart';

Future<void> _pumpAt(WidgetTester tester, Size size, Widget child) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return pumpComponent(tester, child);
}

final Widget _page = SplitPage(
  header: Builder(
    builder: (context) =>
        Text(SplitPage.isSplit(context) ? 'Wide header' : 'Header'),
  ),
  list: (header) => Column(
    children: [
      const TextField(),
      Expanded(
        child: ListView(
          children: [
            ?header,
            for (var i = 0; i < 40; i++) ListTile(title: Text('Track $i')),
          ],
        ),
      ),
    ],
  ),
);

void main() {
  const wide = Size(1200, 800);
  const phone = Size(390, 800);

  testWidgets('should keep the header beside the scrolling list', (
    tester,
  ) async {
    await _pumpAt(tester, wide, _page);
    final header = tester.getRect(find.text('Wide header'));
    expect(
      tester.getRect(find.text('Track 0')).left,
      greaterThan(header.right),
    );

    await tester.drag(find.text('Track 3'), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(tester.getRect(find.text('Wide header')), header);
  });

  testWidgets('should scroll the header with the list on a phone', (
    tester,
  ) async {
    await _pumpAt(tester, phone, _page);
    expect(
      tester.getRect(find.text('Header')).bottom,
      lessThan(tester.getRect(find.text('Track 0')).top),
    );

    await tester.drag(find.text('Track 3'), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('Header').hitTestable(), findsNothing);
  });

  testWidgets('should keep what is being typed when the window changes', (
    tester,
  ) async {
    await _pumpAt(tester, wide, _page);
    await tester.enterText(find.byType(TextField), 'draft');

    await _pumpAt(tester, phone, _page);
    await tester.pumpAndSettle();

    expect(find.text('draft'), findsOneWidget);
  });

  Widget columns() => TileColumnsList(
    itemCount: 5,
    itemBuilder: (_, i) => ListTile(title: Text('Playlist $i')),
  );

  testWidgets('should lay tiles side by side on a wide screen', (tester) async {
    await _pumpAt(tester, const Size(850, 800), columns());

    Offset at(int i) => tester.getTopLeft(find.text('Playlist $i'));
    expect(at(1).dy, at(0).dy);
    expect(at(1).dx, greaterThan(at(0).dx));
    expect(at(2).dy, greaterThan(at(0).dy));
    expect(at(4).dx, at(0).dx);
  });

  testWidgets('should keep one tile per row on a phone', (tester) async {
    await _pumpAt(tester, phone, columns());

    expect(
      tester.getTopLeft(find.text('Playlist 1')).dy,
      greaterThan(tester.getTopLeft(find.text('Playlist 0')).dy),
    );
  });
}
