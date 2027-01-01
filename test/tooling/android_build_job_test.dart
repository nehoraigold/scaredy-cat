import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _ciPath = '.github/workflows/ci.yml';
const _jobName = 'android-build';
const _buildCommand = 'flutter build apk --debug';
const _sharedSetup = 'uses: ./.github/actions/setup-flutter';

final _jobKey = RegExp(r'^  \S[^:]*:\s*$');

String _workflow() => File(_ciPath).readAsStringSync();

// Every check reads only the named job's block, so a matching step in
// another job (such as `verify`) can't satisfy it.
List<String> _jobLines(String jobName) {
  final lines = _workflow().split('\n');
  final start = lines.indexOf('  $jobName:');
  if (start < 0) return const [];
  final rest = lines.skip(start + 1);
  return rest.takeWhile((line) => !_jobKey.hasMatch(line)).toList();
}

List<String> _requireJob(String jobName) {
  final job = _jobLines(jobName);
  expect(job, isNotEmpty, reason: '$_ciPath has no "$jobName" job');
  return job;
}

List<String> _androidJob() => _requireJob(_jobName);

int _lineOf(List<String> job, String text) {
  final index = job.indexWhere((line) => line.contains(text));
  expect(index, isNonNegative, reason: '"$_jobName" lacks "$text"');
  return index;
}

void main() {
  test('AC-1.1: a separate job builds the debug APK', () {
    final job = _androidJob();
    final buildSteps = job.where(
      (line) => line.trim() == 'run: $_buildCommand',
    );

    expect(buildSteps, hasLength(1));
    expect(_requireJob('verify').join('\n'), isNot(contains(_buildCommand)));
  });

  test('AC-1.2: the job sets up Java 17 after checkout', () {
    final job = _androidJob();
    final setupJava = _lineOf(job, 'uses: actions/setup-java@');

    expect(_lineOf(job, 'uses: actions/checkout@'), lessThan(setupJava));
    expect(job.skip(setupJava).join('\n'), contains('java-version: 17'));
  });

  test('AC-1.3: the job enforces the lockfile before building', () {
    final job = _androidJob();
    final pubGet = _lineOf(job, 'run: flutter pub get --enforce-lockfile');

    expect(pubGet, lessThan(_lineOf(job, _buildCommand)));
  });

  test('AC-1.4: the job runs on every PR', () {
    final pathFilter = RegExp(r'^\s*paths(-ignore)?:', multiLine: true);

    expect(_androidJob().where((line) => line.startsWith('    if:')), isEmpty);
    expect(_workflow(), isNot(contains(pathFilter)));
  });

  test('AC-1.5: the job uses no secrets, signing or artifacts', () {
    final job = _androidJob().join('\n');

    expect(job, isNot(contains('secrets.')));
    expect(job, isNot(contains('--release')));
    expect(job.toLowerCase(), isNot(contains('sign')));
    expect(job, isNot(contains('upload-artifact')));
  });

  test('AC-2.1: the job uses the shared setup action after checkout', () {
    final job = _androidJob();

    expect(
      _lineOf(job, 'uses: actions/checkout@'),
      lessThan(_lineOf(job, _sharedSetup)),
    );
  });

  test('AC-2.2: the job defines no Flutter version of its own', () {
    expect(_androidJob().join('\n'), isNot(contains('flutter-version')));
  });

  test('AC-3.1: the testing doc describes the job', () {
    final testing = File('docs/TESTING.md').readAsStringSync();

    expect(testing, contains('`$_jobName`'));
    expect(testing, contains(_buildCommand));
    expect(testing, contains('JDK 17'));
  });

  test("E-1: job checks see only that job's own lines", () {
    final protectedPaths = _requireJob('protected-paths').join('\n');

    expect(_workflow(), contains('flutter pub get'));
    expect(protectedPaths, isNot(contains('flutter pub get')));
    expect(protectedPaths, isNot(contains(_buildCommand)));
  });

  test('E-2: a missing job fails with a message naming it', () {
    final namesTheJob = isA<TestFailure>().having(
      (failure) => failure.message,
      'message',
      contains('"no-such-job"'),
    );

    expect(() => _requireJob('no-such-job'), throwsA(namesTheJob));
  });
}
