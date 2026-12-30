import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ytmusic_client/core/ui/components/app_heading.dart';
import 'package:ytmusic_client/core/ui/components/section_header.dart';

import 'component_harness.dart';

Iterable<File> _sources() =>
    Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

void main() {
  testWidgets('should give the page title the first level', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      Scaffold(
        appBar: AppBar(title: const PageHeading('Settings')),
        body: const SectionHeader('Theme'),
      ),
    );

    final page = tester.getSemantics(find.text('Settings'));
    final section = tester.getSemantics(find.text('Theme'));
    expect(page.getSemanticsData().headingLevel, 1);
    expect(page, isSemantics(isHeader: true));
    expect(section.getSemanticsData().headingLevel, 2);
    handle.dispose();
  });

  test('should give every title of the app a level', () {
    final without = [
      for (final file in _sources())
        if (!file.path.endsWith('app_heading.dart') &&
            file.readAsStringSync().contains(
              RegExp(r'header: true|AppBar\(\s*title: Text\('),
            ))
          file.path,
    ];

    expect(without, isEmpty);
  });
}
