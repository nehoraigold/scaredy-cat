import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import 'workflow_scripts/workflow_yaml.dart';

const _workflows = {
  '.github/workflows/ci.yml': 'ci',
  '.github/workflows/ios-build.yml': 'ios-build',
};

// Actions evaluates these expressions, so the test pins their exact text.
const _groupForEachMainPush =
    "\${{ github.event_name == 'pull_request' && github.ref || github.sha }}";

YamlMap _concurrency(String path) =>
    WorkflowYaml.read(path).root['concurrency'] as YamlMap;

void main() {
  for (final MapEntry(key: path, value: prefix) in _workflows.entries) {
    group(path, () {
      test('#552: each push to main gets a concurrency group of its own', () {
        expect(_concurrency(path)['group'], '$prefix-$_groupForEachMainPush');
      });

      test('#552: a new push to a PR cancels its older run', () {
        expect(_concurrency(path)['cancel-in-progress'], isTrue);
      });
    });
  }
}
