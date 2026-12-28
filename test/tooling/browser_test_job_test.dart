import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _ciPath = '.github/workflows/ci.yml';
const _jobName = 'browser-tests';
const _ddcCommand = r'run: flutter test --platform chrome $FILES';
const _wasmCommand = r'run: flutter test --platform chrome --wasm $FILES';
const _listTool = 'tool/list_browser_tests.dart';

final _jobKey = RegExp(r'^  \S[^:]*:\s*$');

String _workflow() => File(_ciPath).readAsStringSync();

// Every check reads only the named job's block, so a matching step in
// another job (such as `verify`) can't satisfy it.
List<String> _requireJob(String jobName) {
  final lines = _workflow().split('\n');
  final start = lines.indexOf('  $jobName:');
  expect(start, isNonNegative, reason: '$_ciPath has no "$jobName" job');
  final rest = lines.skip(start + 1);
  return rest.takeWhile((line) => !_jobKey.hasMatch(line)).toList();
}

List<String> _browserJob() => _requireJob(_jobName);

int _lineOf(List<String> job, String text) {
  final index = job.indexWhere((line) => line.contains(text));
  expect(index, isNonNegative, reason: '"$_jobName" lacks "$text"');
  return index;
}

Iterable<String> _jobKeys(List<String> job) => job
    .where((line) => RegExp(r'^    \S').hasMatch(line))
    .map((line) => line.trim().split(':').first);

void main() {
  test('AC-12: the job runs on every PR and push to main', () {
    final pathFilter = RegExp(r'^\s*paths(-ignore)?:', multiLine: true);

    expect(_jobKeys(_browserJob()), isNot(contains('if')));
    expect(_workflow(), isNot(contains(pathFilter)));
  });

  test('AC-13: the job runs on ubuntu-latest within 20 minutes, unchained', () {
    final job = _browserJob();

    expect(job, contains('    runs-on: ubuntu-latest'));
    expect(job, contains('    timeout-minutes: 20'));
    expect(_jobKeys(job), isNot(contains('needs')));
  });

  test('AC-14: the steps run in order', () {
    final job = _browserJob();
    final order = [
      'uses: actions/checkout@',
      'uses: ./.github/actions/setup-flutter',
      'run: flutter pub get --enforce-lockfile',
      _listTool,
      _ddcCommand,
      _wasmCommand,
    ].map((text) => _lineOf(job, text)).toList();

    expect(order, [...order]..sort());
  });

  test('AC-15: DDC and wasm each run in their own step', () {
    final job = _browserJob().map((line) => line.trim());

    expect(job.where((line) => line == _ddcCommand), hasLength(1));
    expect(job.where((line) => line == _wasmCommand), hasLength(1));
  });

  test('AC-16: a failing scan fails the find step', () {
    final find = _browserJob()
        .map((line) => line.trim())
        .where((line) => line.contains(_listTool));

    expect(find, ['files=\$(dart run $_listTool)']);
  });

  test('AC-17: test steps get the list through env, never inline', () {
    final job = _browserJob();
    final passedByEnv = job
        .where(
          (line) => line.trim() == r'FILES: ${{ steps.find.outputs.files }}',
        )
        .toList();

    expect(passedByEnv, hasLength(2));
    expect(job.where((line) => line.contains(r'${{')).toList(), passedByEnv);
    expect(job.join('\n'), isNot(contains(RegExp(r'run:.*\$\{\{'))));
  });

  test('AC-18: the job lists no test file by hand', () {
    final job = _browserJob().join('\n');

    expect(job, isNot(contains('shared_preferences_store_web_test')));
    expect(job, isNot(contains(RegExp(r'test/\S+\.dart'))));
  });

  test('AC-19: the job uses no secrets, artifacts or extra permissions', () {
    final job = _browserJob().join('\n');

    expect(job, isNot(contains('secrets.')));
    expect(job, isNot(contains('upload-artifact')));
    expect(job, isNot(contains('permissions:')));
  });

  test('AC-20 (#232 AC-23): the test job still runs the VM tests only', () {
    final vmTests = _requireJob('test').join('\n');

    expect(vmTests, contains('run: flutter test --coverage'));
    expect(vmTests, isNot(contains('--platform chrome')));
  });

  test('AC-23: the testing doc describes the job', () {
    final testing = File('docs/TESTING.md').readAsStringSync();

    expect(testing, isNot(contains("CI doesn't run them yet")));
    expect(testing, contains('`$_jobName`'));
    expect(testing, contains('flutter test --platform chrome'));
    expect(testing, contains('--wasm'));
    expect(testing, contains(_listTool));
    expect(testing, contains('empty scan fails the job'));
  });
}
