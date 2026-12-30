import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'step_result.dart';
import 'workflow_step.dart';
import 'workflow_step_runner.dart';

/// Runs [script] as the only step of a workflow.
Future<StepResult> _run(
  String script, {
  Map<String, List<Object?>> responses = const {},
  Set<String> failingCommands = const {},
}) => runWorkflowStep(
  WorkflowStep.parse(
    'jobs: {try: {steps: [{name: Try, run: ${_quoted(script)}}]}}',
    job: 'try',
    name: 'Try',
  ),
  context: {'GH_TOKEN': 'dummy-token'},
  responses: responses,
  failingCommands: failingCommands,
);

String _quoted(String script) => "'${script.replaceAll("'", "''")}'";

void main() {
  test('AC-1: a script sees no variables of the parent process', () async {
    final result = await _run('env');
    final names = result.log
        .trim()
        .split('\n')
        .map((line) => line.split('=').first);
    const setByBash = {'PWD', 'SHLVL', '_'};

    expect(Platform.environment, contains('HOME'));
    expect(names.toSet().difference(setByBash), {
      'GH_TOKEN',
      'GITHUB_OUTPUT',
      'PATH',
    });
  });

  for (final (command, problem) in [
    ('gh issue list', 'unknown command: issue list'),
    ('gh api things', 'no response for: things'),
    ('gh pr list --json number', 'no --repo: pr list'),
    ('gh api things --method DELETE', 'unknown option: --method'),
  ]) {
    test('AC-1: "$command" exits 1 and says why', () async {
      final result = await _run(command);

      expect(result.exitCode, 1);
      expect(result.errors, contains(problem));
      expect(result.commands, [command]);
    });
  }

  test('gh pr list returns only the fields named in --json', () async {
    final responses = {
      'pr list': [
        [
          {'number': 12, 'title': 'Fix'},
        ],
      ],
    };

    Future<StepResult> list(String field) =>
        _run('gh pr list --repo o/r --json $field', responses: responses);

    final known = await list('number');
    final unknown = await list('size');

    expect(known.log, '[{"number":12}]\n');
    expect(unknown.exitCode, 1);
    expect(unknown.errors, contains('no field: size'));
  });

  test('a command told to fail does, and only that one', () async {
    final result = await _run(
      'gh run rerun 7 || echo failed; gh run rerun 70 && echo done',
      failingCommands: {'run rerun 7'},
    );

    expect(result.log, 'failed\ndone\n');
  });

  test('AC-3: gh api serves both pages only with --paginate', () async {
    final responses = {
      'things': [
        [1, 2],
        [3],
      ],
    };

    final all = await _run(
      "gh api things --paginate --jq '.[]'",
      responses: responses,
    );
    final first = await _run("gh api things --jq '.[]'", responses: responses);

    expect(all.log, '1\n2\n3\n');
    expect(first.log, '1\n2\n');
  });

  test('gh api serves the pages before a failed one, then exits 1', () async {
    final result = await _run(
      "gh api things --paginate --jq '.[]'",
      responses: {
        'things': [
          [1, 2],
          failedPage,
        ],
      },
    );

    expect(result.exitCode, 1);
    expect(result.log, '1\n2\n');
    expect(result.errors, contains('failed page of: things'));
  });
}
