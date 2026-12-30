import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';
import 'design_gate_steps.dart';
import 'step_result.dart';
import 'workflow_step_runner.dart';

const _editIssue = 'issue edit 12 --repo ${AgentPipelineSteps.repository}';

Future<StepResult> _signOff(
  String reply, {
  Set<String> failingCommands = const {},
}) => runWorkflowStep(
  DesignGateSteps.signOff(),
  context: DesignGateSteps.signOffContext(reply: reply),
  responses: const {},
  failingCommands: failingCommands,
);

void _expectNotSignedOff(StepResult result) {
  expect(result.exitCode, 0);
  expect(
    result.log,
    'Not a plain approval, so the designer reads the reply.\n',
  );
  expect(result.commands, isEmpty);
}

void main() {
  for (final reply in [
    'Approved',
    'approved',
    'APPROVED',
    '  Approved.  ',
    'Approved!',
    'Approved\r\n',
  ]) {
    test('AC-12: ${jsonEncode(reply)} signs off the design', () async {
      final result = await _signOff(reply);

      expect(result.exitCode, 0);
      expect(result.commands, [
        'gh $_editIssue --remove-label design-signed-off',
        'gh $_editIssue --add-label design-signed-off',
        'gh $_editIssue --remove-label needs-design',
        'gh $_editIssue --add-label needs-tech-plan',
      ]);
    });
  }

  for (final reply in [
    'Approved, but move the button',
    'Approved\n\nbut change the color',
    'Approved?',
    'Not approved',
    'I approved',
    'Approve',
    '**Approved**',
    '👍',
    '',
  ]) {
    test("AC-13: ${jsonEncode(reply)} doesn't sign off the design", () async {
      _expectNotSignedOff(await _signOff(reply));
    });
  }

  for (final reply in [
    r'$(gh issue edit 12 --add-label design-minor)',
    'Approved"; gh issue edit 12 --add-label design-minor; "',
  ]) {
    test('AC-14: shell syntax in a reply never runs: $reply', () async {
      _expectNotSignedOff(await _signOff(reply));
    });
  }

  test('AC-15: a failed sign-off keeps the issue in needs-design', () async {
    const addSignOff = '$_editIssue --add-label design-signed-off';

    final result = await _signOff('Approved', failingCommands: {addSignOff});

    expect(result.exitCode, isNonZero);
    expect(result.commands, [
      'gh $_editIssue --remove-label design-signed-off',
      'gh $addSignOff',
    ]);
  });
}
