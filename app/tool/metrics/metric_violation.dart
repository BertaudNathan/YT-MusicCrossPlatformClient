/// Size rules from CLAUDE.md §1.2, checked by `tool/check_metrics.dart`.
enum MetricKind {
  functionLength('function body'),
  fileLength('file'),
  classLength('class'),
  positionalParameters('parameter list');

  new(this.subject);

  final String subject;

  String get unit => this == MetricKind.positionalParameters
      ? 'positional parameters'
      : 'lines';
}

/// Maximum sizes allowed by the project rules.
class MetricLimits {
  const new({
    this.functionLines = 30,
    this.fileLines = 300,
    this.classLines = 200,
    this.positionalParameters = 4,
  });

  final int functionLines;
  final int fileLines;
  final int classLines;
  final int positionalParameters;
}

/// One rule broken at a given place in a file.
class MetricViolation {
  const new({
    required this.path,
    required this.line,
    required this.kind,
    required this.actual,
    required this.limit,
  });

  final String path;
  final int line;
  final MetricKind kind;
  final int actual;
  final int limit;

  @override
  String toString() =>
      '$path:$line: ${kind.subject} has $actual ${kind.unit} (max $limit)';
}
