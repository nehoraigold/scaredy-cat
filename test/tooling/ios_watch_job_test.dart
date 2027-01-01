import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import 'text_expectations.dart';
import 'workflow_scripts/workflow_yaml.dart';

const _watchScript = 'tool/watch/test.sh';
const _hasNoWatchApp = "hashFiles('$_watchScript') == ''";
const _hasWatchApp = "hashFiles('$_watchScript') != ''";

final _workflow = WorkflowYaml.read('.github/workflows/ios-build.yml');

YamlMap _watchStep(String name) =>
    _workflow.stepsOf('watch').singleWhere((step) => step['name'] == name);

YamlMap _uploadStepOf(String job) => _workflow
    .stepsOf(job)
    .singleWhere((step) => '${step['uses']}'.contains('upload-artifact@'));

void main() {
  test('#519 AC-1: the watch job runs on macOS, unchained and read-only', () {
    final settings = {..._workflow.jobs['watch']!}..remove('steps');

    expect(settings, {'runs-on': 'macos-latest', 'timeout-minutes': 30});
    expect(_workflow.root['permissions'], {'contents': 'read'});
  });

  test('#519 AC-1: the watch job starts with the setup steps of build', () {
    final setup = _workflow.stepsOf('watch').take(3).toList();

    expect(setup, _workflow.stepsOf('build').take(3));
    expect(setup[0]['uses'], startsWith('actions/checkout@'));
    expect(setup[1]['uses'], './.github/actions/setup-flutter');
    expect(setup[2]['run'], 'flutter pub get --enforce-lockfile');
  });

  for (final event in ['pull_request', 'push']) {
    test('#519 AC-2: a $event that changes the watch script runs the jobs', () {
      final trigger = (_workflow.root['on'] as YamlMap)[event] as YamlMap;

      expect(
        trigger['paths'],
        unorderedEquals([
          'ios/**',
          'tool/watch/**',
          'pubspec.yaml',
          'pubspec.lock',
          '.github/actions/setup-flutter/**',
          '.github/workflows/ios-build.yml',
        ]),
      );
    });
  }

  test('#519 AC-3: without a watch app, the job only says so', () {
    final notice = _watchStep('Say that there is no watch app yet');

    expect(notice['if'], _hasNoWatchApp);
    expectAll(notice['run'] as String, ['::notice::', 'No watch app yet']);
  });

  test('#519 AC-3: a failing or hung watch script fails the job', () {
    expect(_watchStep('Test the watch app'), {
      'name': 'Test the watch app',
      'if': _hasWatchApp,
      'timeout-minutes': 20,
      'run': 'bash $_watchScript',
    });
  });

  test('#519 AC-4: the results are uploaded, also when the script fails', () {
    final upload = _uploadStepOf('watch');

    expect(upload['if'], '\${{ !cancelled() && $_hasWatchApp }}');
    expect(upload['uses'], _uploadStepOf('build')['uses']);
    expect(upload['with'], {
      'name': 'watch-results',
      'path': 'build/watch/',
      'if-no-files-found': 'error',
    });
  });

  test('#519 AC-18: the testing doc describes the watch job', () {
    expectAll(File('docs/TESTING.md').readAsStringSync(), [
      'the `watch` job of `ios-build.yml`',
      '`bash $_watchScript`',
      '`build/watch/`',
      '`watch-results`',
      "It isn't a required check",
    ]);
  });
}
