import 'dart:io';

import 'metrics/project_scanner.dart';

/// Fails when a hand-written file breaks the size rules of CLAUDE.md §1.2.
///
/// Run from `app/`: `dart run tool/check_metrics.dart`.
void main() {
  final violations = scanProject(Directory.current);
  stderr.writeAll(violations.map((violation) => '$violation\n'));
  stdout.writeln('check_metrics: ${violations.length} violation(s)');
  exitCode = violations.isEmpty ? 0 : 1;
}
