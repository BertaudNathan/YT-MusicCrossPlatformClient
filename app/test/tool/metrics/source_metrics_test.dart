import 'package:flutter_test/flutter_test.dart';

import '../../../tool/metrics/source_metrics.dart';

const _limits = MetricLimits(
  functionLines: 3,
  fileLines: 20,
  classLines: 6,
  positionalParameters: 2,
);

List<MetricViolation> _check(String source, {bool checkFunctions = true}) =>
    checkSource(
      'a.dart',
      source,
      limits: _limits,
      checkFunctions: checkFunctions,
    );

String _lines(int count) => List.generate(count, (i) => '  f$i();').join('\n');

void main() {
  group('function length', () {
    test('should accept a body at the limit when blank lines pad it', () {
      final source = 'void f() {\n${_lines(3)}\n\n\n}\n';
      expect(_check(source), isEmpty);
    });

    test('should report line and size when a body exceeds the limit', () {
      final source = '\nvoid f() {\n${_lines(4)}\n}\n';
      final violations = _check(source);
      expect(violations, hasLength(1));
      expect(violations.single.kind, MetricKind.functionLength);
      expect(violations.single.line, 2);
      expect(violations.single.actual, 4);
    });

    test('should report a method when its expression body is too long', () {
      const source =
          'class A {\n  int m() => 1 +\n    2 +\n    3 +\n'
          '    4;\n}\n';
      expect(_check(source).single.kind, MetricKind.functionLength);
    });

    test('should skip bodies when function checks are disabled', () {
      final source = 'void main() {\n${_lines(10)}\n}\n';
      expect(_check(source, checkFunctions: false), isEmpty);
    });
  });

  group('positional parameters', () {
    test('should accept extra parameters when they are named', () {
      expect(_check('void f(int a, int b, {int? c, int? d}) {}'), isEmpty);
    });

    test('should count optional ones when positionals exceed the limit', () {
      final violation = _check('void f(int a, int b, [int? c]) {}').single;
      expect(violation.kind, MetricKind.positionalParameters);
      expect(violation.actual, 3);
    });

    test('should accept an override, whose signature is inherited', () {
      const source =
          'class B extends A {\n'
          '  @override\n'
          '  void f(int a, int b, int c) {}\n'
          '}\n';
      expect(_check(source), isEmpty);
    });

    test('should still count a function local to an override', () {
      const source =
          'class B extends A {\n'
          '  @override\n'
          '  void f() { void g(int a, int b, int c) {} }\n'
          '}\n';
      expect(_check(source).single.kind, MetricKind.positionalParameters);
    });
  });

  test('should report a class when it spans more lines than the limit', () {
    final source =
        'class A {\n${List.filled(6, '  int x = 0;').join('\n')}'
        '\n}\n';
    final violation = _check(source).single;
    expect(violation.kind, MetricKind.classLength);
    expect(violation.actual, 8);
  });

  test('should report line 1 when the file exceeds the limit', () {
    final source = List.filled(21, '// line').join('\n');
    final violation = _check(source, checkFunctions: false).single;
    expect(violation.kind, MetricKind.fileLength);
    expect(violation.line, 1);
  });

  test('should print path:line and the rule when formatted', () {
    const violation = MetricViolation(
      path: 'lib/a.dart',
      line: 4,
      kind: MetricKind.functionLength,
      actual: 31,
      limit: 30,
    );
    expect(
      violation.toString(),
      'lib/a.dart:4: function body has 31 lines (max 30)',
    );
  });
}
