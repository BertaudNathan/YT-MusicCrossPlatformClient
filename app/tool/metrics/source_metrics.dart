import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import 'metric_violation.dart';

export 'metric_violation.dart';

/// Checks one Dart source against [limits].
///
/// Function bodies count their non-blank lines, braces excluded; classes and
/// files count every line they span. [checkFunctions] is off for tests, whose
/// `main` grows with each `group`.
List<MetricViolation> checkSource(
  String path,
  String source, {
  MetricLimits limits = const MetricLimits(),
  bool checkFunctions = true,
}) {
  final parsed = parseString(content: source, throwIfDiagnostics: false);
  final visitor = _MetricsVisitor(
    path: path,
    source: source,
    lineInfo: parsed.lineInfo,
    limits: limits,
    checkFunctions: checkFunctions,
  );
  parsed.unit.accept(visitor);
  return [..._fileViolation(path, parsed.lineInfo, limits), ...visitor.found];
}

List<MetricViolation> _fileViolation(
  String path,
  LineInfo lineInfo,
  MetricLimits limits,
) {
  final lines = lineInfo.lineCount;
  if (lines <= limits.fileLines) return const [];
  return [
    MetricViolation(
      path: path,
      line: 1,
      kind: MetricKind.fileLength,
      actual: lines,
      limit: limits.fileLines,
    ),
  ];
}

int _nonBlankLines(String text) =>
    text.split('\n').where((line) => line.trim().isNotEmpty).length;

class _MetricsVisitor extends RecursiveAstVisitor<void> {
  new({
    required this.path,
    required this.source,
    required this.lineInfo,
    required this.limits,
    required this.checkFunctions,
  });

  final String path;
  final String source;
  final LineInfo lineInfo;
  final MetricLimits limits;
  final bool checkFunctions;
  final found = <MetricViolation>[];

  int _lineOf(int offset) => lineInfo.getLocation(offset).lineNumber;

  void _report(AstNode node, MetricKind kind, int actual, int limit) {
    if (actual <= limit) return;
    found.add(
      MetricViolation(
        path: path,
        line: _lineOf(node.offset),
        kind: kind,
        actual: actual,
        limit: limit,
      ),
    );
  }

  void _checkBody(AstNode node, String inner) {
    if (!checkFunctions) return;
    final lines = _nonBlankLines(inner);
    _report(node, MetricKind.functionLength, lines, limits.functionLines);
  }

  void _checkSpan(AstNode node) {
    final lines = _lineOf(node.end) - _lineOf(node.offset) + 1;
    _report(node, MetricKind.classLength, lines, limits.classLines);
  }

  @override
  void visitBlockFunctionBody(BlockFunctionBody node) {
    final block = node.block;
    final start = block.leftBracket.end;
    _checkBody(node, source.substring(start, block.rightBracket.offset));
    super.visitBlockFunctionBody(node);
  }

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    final expression = node.expression;
    _checkBody(node, source.substring(expression.offset, expression.end));
    super.visitExpressionFunctionBody(node);
  }

  /// An override takes the signature of the method it replaces (for example
  /// Flutter's `buildTransitions`): its parameters are not ours to choose.
  static bool _isOverride(FormalParameterList node) {
    final method = node.parent;
    return method is MethodDeclaration &&
        method.metadata.any((annotation) => annotation.name.name == 'override');
  }

  @override
  void visitFormalParameterList(FormalParameterList node) {
    if (_isOverride(node)) return super.visitFormalParameterList(node);
    final positional = node.parameters.where((p) => p.isPositional).length;
    final limit = limits.positionalParameters;
    _report(node, MetricKind.positionalParameters, positional, limit);
    super.visitFormalParameterList(node);
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    _checkSpan(node);
    super.visitClassDeclaration(node);
  }

  @override
  void visitMixinDeclaration(MixinDeclaration node) {
    _checkSpan(node);
    super.visitMixinDeclaration(node);
  }

  @override
  void visitEnumDeclaration(EnumDeclaration node) {
    _checkSpan(node);
    super.visitEnumDeclaration(node);
  }
}
