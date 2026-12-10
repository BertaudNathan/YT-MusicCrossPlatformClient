import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/metrics/project_scanner.dart';

const _tooLong = 'void f() {\n  a();\n  b();\n}\n';
const _limits = MetricLimits(functionLines: 1);

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('metrics_'));
  tearDown(() => root.deleteSync(recursive: true));

  void write(String relative, String content) {
    File('${root.path}/$relative')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  List<String> scanPaths() => scanProject(
    root,
    limits: _limits,
  ).map((violation) => violation.path).toList();

  test('should report relative paths when lib or tool break a rule', () {
    write('lib/a.dart', _tooLong);
    write('tool/b.dart', _tooLong);
    expect(scanPaths(), unorderedEquals(['lib/a.dart', 'tool/b.dart']));
  });

  test('should skip function bodies when the file is a test', () {
    write('test/a_test.dart', _tooLong);
    expect(scanPaths(), isEmpty);
  });

  test('should ignore files when they are generated or not Dart', () {
    write('lib/a.g.dart', _tooLong);
    write('lib/a.freezed.dart', _tooLong);
    write('lib/l10n/generated/app_localizations.dart', _tooLong);
    write('lib/notes.txt', _tooLong);
    expect(scanPaths(), isEmpty);
  });

  test('should report nothing when folders are missing', () {
    expect(scanPaths(), isEmpty);
  });
}
