import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';
import 'step_result.dart';
import 'workflow_step.dart';
import 'workflow_step_runner.dart';

const _plainShell = ['bash', '-e'];
const _pipefailShell = ['bash', '--noprofile', '--norc', '-eo', 'pipefail'];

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

/// [script] as it's indented under `run: |` in the workflow file.
String _indented(String script) => script
    .trimRight()
    .split('\n')
    .map((line) => line.isEmpty ? line : '          $line')
    .join('\n');

void main() {
  for (final (name, read, shell, limits) in [
    (
      'owner review label',
      AgentPipelineSteps.labelOwnerReview,
      _plainShell,
      {'MAX_ROUNDS': '3'},
    ),
    (
      'round count',
      AgentPipelineSteps.countRounds,
      _plainShell,
      {'MAX_ROUNDS': '3'},
    ),
    (
      'retry',
      AgentPipelineSteps.retryFailedRuns,
      _pipefailShell,
      {'MAX_RETRIES': '3', 'LOOKBACK_DAYS': '7'},
    ),
  ]) {
    test('AC-1: the $name script, shell and limits are the YAML ones', () {
      final step = read();
      final workflow = File(AgentPipelineSteps.workflowPath).readAsStringSync();
      final context = AgentPipelineSteps.context(event: 'schedule');

      expect(workflow, contains('run: |\n${_indented(step.script)}\n'));
      expect(step.shell, shell);
      expect(step.environment(context), {...context, ...limits});
    });
  }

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
}
