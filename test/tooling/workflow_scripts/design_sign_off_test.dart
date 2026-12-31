import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';
import 'design_gate_steps.dart';
import 'step_result.dart';
import 'workflow_step_runner.dart';

const _editIssue = 'issue edit 12 --repo ${AgentPipelineSteps.repository}';

const _withChanges = 'design-signed-off-with-changes';

Future<StepResult> _signOff(
  String reply, {
  bool hasSignOffWithChanges = false,
  Set<String> failingCommands = const {},
}) => runWorkflowStep(
  DesignGateSteps.signOff(),
  context: DesignGateSteps.signOffContext(
    reply: reply,
    hasSignOffWithChanges: hasSignOffWithChanges,
  ),
  responses: const {},
  failingCommands: failingCommands,
);

void _expectNotSignedOff(StepResult result) {
  expect(result.exitCode, 0);
  expect(result.log, 'Not an approval, so the designer reads the reply.\n');
  expect(result.commands, isEmpty);
}

void _expectSignedOffWithChanges(StepResult result) {
  expect(result.exitCode, 0);
  expect(
    result.log,
    'Approved with comments, so the designer applies them and hands off.\n',
  );
  expect(result.commands, ['gh $_editIssue --add-label $_withChanges']);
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
    'A, approved',
    'I approve design B',
    'I approved',
    'Approve',
    '**Approved**',
  ]) {
    test('${jsonEncode(reply)} signs off the design with changes', () async {
      _expectSignedOffWithChanges(await _signOff(reply));
    });
  }

  for (final reply in [
    'Not approved',
    'Not yet approved, change the color',
    "Can't approve this",
    'Can’t approve this',
    'Never approve a modal here',
    'Unapproved',
    'Approvedd',
    'Move the button',
    '👍',
    '',
  ]) {
    test("AC-13: ${jsonEncode(reply)} doesn't sign off the design", () async {
      _expectNotSignedOff(await _signOff(reply));
    });
  }

  test('a later reply removes an earlier sign-off with changes', () async {
    final result = await _signOff(
      'Make it bigger',
      hasSignOffWithChanges: true,
    );

    expect(result.exitCode, 0);
    expect(result.commands, ['gh $_editIssue --remove-label $_withChanges']);
  });

  test('a new sign-off with changes replaces the earlier one', () async {
    final result = await _signOff(
      'Approved, and make it bigger',
      hasSignOffWithChanges: true,
    );

    expect(result.exitCode, 0);
    expect(result.commands, [
      'gh $_editIssue --remove-label $_withChanges',
      'gh $_editIssue --add-label $_withChanges',
    ]);
  });

  test('a plain approval replaces a sign-off with changes', () async {
    final result = await _signOff('Approved', hasSignOffWithChanges: true);

    expect(result.exitCode, 0);
    expect(
      result.commands.first,
      'gh $_editIssue --remove-label $_withChanges',
    );
    expect(result.commands.skip(1), [
      'gh $_editIssue --remove-label design-signed-off',
      'gh $_editIssue --add-label design-signed-off',
      'gh $_editIssue --remove-label needs-design',
      'gh $_editIssue --add-label needs-tech-plan',
    ]);
  });

  test(r'AC-14: shell syntax in a reply never runs: $(...)', () async {
    _expectNotSignedOff(
      await _signOff(r'$(gh issue edit 12 --add-label design-minor)'),
    );
  });

  test('AC-14: shell syntax in an approval never runs: quotes', () async {
    _expectSignedOffWithChanges(
      await _signOff('Approved"; gh issue edit 12 --add-label design-minor; "'),
    );
  });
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
