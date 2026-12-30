import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';
import 'agent_run_samples.dart';
import 'agent_run_steps.dart';
import 'reviewer.dart';
import 'step_result.dart';
import 'workflow_step_runner.dart';

/// Runs the check after [reviewer] reviewed a PR that now has [labels].
Future<StepResult> _check(
  Reviewer reviewer,
  List<String> labels, {
  Set<String> failingCommands = const {},
}) => runWorkflowStep(
  AgentRunSteps.requireVerdict(),
  context: AgentRunSteps.verdictContext(reviewer),
  responses: {
    'pr view 12': [AgentRunSamples.openPr(labels: labels)],
  },
  failingCommands: failingCommands,
);

void _expectPasses(StepResult result) {
  expect(result.exitCode, 0, reason: result.errors);
  expect(result.log, 'PR #12 has a verdict.\n');
  expect(result.writes, isEmpty);
}

void _expectFails(StepResult result, Reviewer reviewer) {
  expect(result.exitCode, isNonZero);
  expect(
    result.log,
    startsWith('::error::The ${reviewer.role} ended without approving PR #12 '),
  );
  expect(result.writes, isEmpty);
}

void main() {
  for (final reviewer in Reviewer.values) {
    final Reviewer(:role, :approvalLabel) = reviewer;

    test('#416 AC-1: fails when the $role left no label', () async {
      _expectFails(await _check(reviewer, []), reviewer);
    });

    test('#416 AC-4: passes when the $role approved', () async {
      _expectPasses(await _check(reviewer, ['bug', approvalLabel, 'P2']));
    });

    test('#416 AC-6: fails when the $role only asked the owner', () async {
      _expectFails(await _check(reviewer, ['needs-human']), reviewer);
    });

    test('#416 AC-6: passes when the $role approved and asked the '
        'owner', () async {
      _expectPasses(await _check(reviewer, ['needs-human', approvalLabel]));
    });
  }

  for (final (name, labels) in [
    (
      "AC-2: another reviewer's approval",
      ['arch-approved', 'design-approved', 'bug'],
    ),
    (
      'AC-3: a label that only looks like a verdict',
      ['qa-approved-old', 'not-qa-approved', 'changes-requested-later'],
    ),
  ]) {
    test("#416 $name doesn't count", () async {
      _expectFails(await _check(Reviewer.qa, labels), Reviewer.qa);
    });
  }

  for (final labels in [
    ['changes-requested'],
    ['changes-requested', 'needs-human'],
  ]) {
    test('#416 AC-5: passes on ${labels.join(' with ')}', () async {
      _expectPasses(await _check(Reviewer.qa, labels));
    });
  }

  test('#416 AC-7: a failed label request fails without judging', () async {
    final result = await _check(
      Reviewer.qa,
      [Reviewer.qa.approvalLabel],
      failingCommands: {'pr view 12'},
    );

    expect(result.exitCode, isNonZero);
    expect(result.errors, contains('told to fail: pr view 12'));
    expect(result.log, isEmpty);
    expect(result.writes, isEmpty);
  });

  test('#416 AC-8: names the repository, whatever the checkout is', () async {
    final result = await _check(Reviewer.qa, [Reviewer.qa.approvalLabel]);

    _expectPasses(result);
    expect(result.commands, [
      startsWith('gh pr view 12 --repo ${AgentPipelineSteps.repository} '),
    ]);
  });
}
