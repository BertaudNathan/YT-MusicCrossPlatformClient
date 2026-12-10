import 'dart:io';

import 'source_metrics.dart';

export 'source_metrics.dart';

/// Folders scanned, and whether their function bodies are checked.
const _folders = {'lib': true, 'tool': true, 'test': false};

final _generated = RegExp(r'(\.g\.dart|\.freezed\.dart)$|/generated/');

/// Checks every hand-written Dart file of the project rooted at [root].
List<MetricViolation> scanProject(
  Directory root, {
  MetricLimits limits = const MetricLimits(),
}) => [
  for (final MapEntry(key: folder, value: checkFunctions) in _folders.entries)
    for (final file in _dartFiles(Directory('${root.path}/$folder')))
      ...checkSource(
        _relative(root, file),
        file.readAsStringSync(),
        limits: limits,
        checkFunctions: checkFunctions,
      ),
];

Iterable<File> _dartFiles(Directory folder) {
  if (!folder.existsSync()) return const [];
  return folder
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .where((file) => !_generated.hasMatch(_slashes(file.path)));
}

String _relative(Directory root, File file) =>
    _slashes(file.path.substring(root.path.length + 1));

String _slashes(String path) => path.replaceAll(r'\', '/');
