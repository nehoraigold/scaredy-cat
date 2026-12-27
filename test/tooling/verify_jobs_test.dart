import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _ciPath = '.github/workflows/ci.yml';
const _vmTestCommand = r'run: flutter test --coverage $FILES';

final _jobKey = RegExp(r'^  \S[^:]*:\s*$');

String _workflow() => File(_ciPath).readAsStringSync();

// Every check reads only the named job's block, so a matching step in
// another job can't satisfy it.
List<String> _requireJob(String jobName) {
  final lines = _workflow().split('\n');
  final start = lines.indexOf('  $jobName:');
  expect(start, isNonNegative, reason: '$_ciPath has no "$jobName" job');
  final rest = lines.skip(start + 1);
  return rest.takeWhile((line) => !_jobKey.hasMatch(line)).toList();
}

int _lineOf(List<String> job, String text) {
  final index = job.indexWhere((line) => line.contains(text));
  expect(index, isNonNegative, reason: 'job lacks "$text"');
  return index;
}

void _expectInOrder(List<String> job, List<String> texts) {
  final order = texts.map((text) => _lineOf(job, text)).toList();
  expect(order, [...order]..sort());
}

void main() {
  test('AC-19: the workflow keeps verify next to the new jobs', () {
    final jobs = [
      'lint',
      'plan-shards',
      'test',
      'verify',
      'android-build',
      'browser-tests',
    ];

    for (final job in jobs) {
      expect(_requireJob(job), isNotEmpty);
    }
  });

  test('AC-20: lint runs format and analyze, and no tests', () {
    final lint = _requireJob('lint');

    _expectInOrder(lint, [
      'run: flutter pub get --enforce-lockfile',
      'run: dart format --output=none --set-exit-if-changed lib test tool',
      'run: flutter analyze',
      'git status --porcelain',
    ]);
    expect(lint.join('\n'), isNot(contains('flutter test')));
  });

  test('the shard count grows with the test files, from 4 up to 8', () {
    final plan = _requireJob('plan-shards');

    expect(plan, contains('          FILES_PER_SHARD: 75'));
    expect(plan, contains('          MIN_SHARDS: 4'));
    expect(plan, contains('          MAX_SHARDS: 8'));
    expect(plan, contains(r'      shards: ${{ steps.plan.outputs.shards }}'));
    expect(plan.join('\n'), contains("find test -type f -name '*_test.dart'"));
  });

  test('AC-21: test shards run every file once, with coverage', () {
    final shard = _requireJob('test');
    final text = shard.join('\n');

    expect(shard, contains('      fail-fast: false'));
    expect(shard, contains('    needs: plan-shards'));
    expect(
      shard,
      contains(
        r'        shard: ${{ fromJSON(needs.plan-shards.outputs.shards) }}',
      ),
    );
    _expectInOrder(shard, [
      'run: dart run tool/generate_coverage_imports.dart',
      'tool/list_test_shard.dart',
      _vmTestCommand,
      'git status --porcelain',
      'name: coverage-shard-',
    ]);
    expect(text, contains(r'${{ strategy.job-index }}'));
    expect(text, contains(r'${{ strategy.job-total }}'));
    expect(text, contains(r'FILES: ${{ steps.find.outputs.files }}'));
    expect(text, contains('if-no-files-found: error'));
    expect(text, isNot(contains('--platform chrome')));
    expect(text, isNot(contains('--total-shards')));
  });

  test('AC-21: the file list reaches flutter test only through env', () {
    final runLines = _requireJob('test')
        .where((line) => line.contains('flutter test'))
        .map((l) => l.trim());

    expect(runLines, [_vmTestCommand]);
  });

  test('AC-22: verify fails on a failed dependency, then gates coverage', () {
    final verify = _requireJob('verify');
    final text = verify.join('\n');
    final firstStep = verify.indexWhere((line) => line.startsWith('      - '));

    expect(verify, contains('    needs: [lint, test]'));
    expect(verify, contains(r'    if: ${{ !cancelled() }}'));
    expect(
      verify[firstStep],
      contains('Fail unless lint and every test shard passed'),
    );
    expect(text, contains("needs.lint.result != 'success'"));
    expect(text, contains("needs.test.result != 'success'"));
    _expectInOrder(verify, [
      'run: dart run tool/generate_coverage_imports.dart',
      'pattern: coverage-shard-*',
      'run: dart run tool/merge_coverage.dart coverage/lcov.info',
      'run: dart run tool/check_coverage.dart',
    ]);
    expect(text, isNot(contains('flutter test')));
  });

  test('AC-24: the testing doc describes the sharded layout', () {
    final testing = File('docs/TESTING.md').readAsStringSync();

    expect(testing, contains('tool/list_test_shard.dart'));
    expect(testing, contains('tool/merge_coverage.dart'));
    expect(testing, contains('needs no CI edit'));
    expect(
      testing,
      contains(
        'CI splits test files across shards, so every test file must pass '
        'when run on its own (why: #232).',
      ),
    );
  });
}
