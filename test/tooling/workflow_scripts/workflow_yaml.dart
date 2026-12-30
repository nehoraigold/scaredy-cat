import 'dart:io';

import 'package:yaml/yaml.dart';

/// A workflow file as parsed YAML, to check the settings only Actions can
/// evaluate.
final class WorkflowYaml {
  WorkflowYaml.read(String path)
    : root = loadYaml(File(path).readAsStringSync()) as YamlMap;

  final YamlMap root;

  Map<String, YamlMap> get jobs =>
      (root['jobs'] as YamlMap).cast<String, YamlMap>();

  List<YamlMap> stepsOf(String job) =>
      (jobs[job]!['steps'] as YamlList).cast<YamlMap>();
}
