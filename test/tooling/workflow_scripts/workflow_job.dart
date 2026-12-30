import 'dart:io';

import 'package:yaml/yaml.dart';

/// The parts of a job that only Actions can evaluate, such as its `if:` and
/// outputs, exactly as the workflow file has them.
final class WorkflowJob {
  /// Throws a [StateError] naming the job if it's missing.
  factory WorkflowJob.read(String workflowPath, {required String job}) {
    final workflow = loadYaml(File(workflowPath).readAsStringSync()) as YamlMap;
    final jobMap = (workflow['jobs'] as YamlMap)[job] as YamlMap?;
    if (jobMap == null) throw StateError('No job "$job" in $workflowPath');
    return WorkflowJob._(jobMap);
  }

  WorkflowJob._(this._job);

  final YamlMap _job;

  String get condition => _job['if'] as String;

  YamlMap get concurrency => _job['concurrency'] as YamlMap;

  YamlMap get outputs => _job['outputs'] as YamlMap;

  List<Object?> get stepNames => [for (final step in _steps) step['name']];

  YamlMap stepNamed(String name) =>
      _steps.singleWhere((step) => step['name'] == name);

  Iterable<YamlMap> get _steps => (_job['steps'] as YamlList).cast<YamlMap>();
}
