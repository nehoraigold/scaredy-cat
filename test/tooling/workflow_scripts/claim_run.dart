import 'package:flutter_test/flutter_test.dart';

import 'fake_date.dart';
import 'queue_samples.dart';
import 'step_result.dart';
import 'workflow_step.dart';
import 'workflow_step_runner.dart';

const nothingReady = "Nothing ready in '${QueueSamples.queueLabel}'.\n";

/// Runs the claim step of `agent.yml`, which executes the real script.
///
/// The issue lists come from [listed] when it differs from [issues], because
/// GitHub's search can lag behind a change.
Future<StepResult> runClaim(
  List<Map<String, Object?>> issues, {
  int? eventIssue,
  String wipLimit = '',
  List<Map<String, Object?>> pullRequests = const [],
  List<Map<String, Object?>>? listed,
  Set<String> failingCommands = const {},
}) => runWorkflowStep(
  WorkflowStep.read(
    '.github/workflows/agent.yml',
    job: 'claim',
    name: 'Claim next issue',
  ),
  context: {
    'GH_TOKEN': 'dummy-token',
    'QUEUE_LABEL': QueueSamples.queueLabel,
    'EVENT_ISSUE': '${eventIssue ?? ''}',
    'WIP_LIMIT': wipLimit,
  },
  responses: {
    'pr list': [pullRequests],
    'issue list': [listed ?? issues],
    for (final issue in issues) 'issue view ${issue['number']}': [issue],
  },
  failingCommands: failingCommands,
);

String claimCommand(int issue) =>
    'gh issue edit $issue --add-label in-progress';

void expectClaims(StepResult result, int issue) {
  expect(result.exitCode, 0, reason: result.errors);
  expect(
    result.log,
    "Claimed issue #$issue from '${QueueSamples.queueLabel}'.\n",
  );
  expect(result.writes, [claimCommand(issue)]);
  expect(result.outputs, {'number': '$issue', 'claimed_at': fakeDate});
}

void expectClaimsNothing(StepResult result, {String log = nothingReady}) {
  expect(result.exitCode, 0, reason: result.errors);
  expect(result.log, log);
  expect(result.writes, isEmpty);
  expect(result.outputs, isEmpty);
}

/// Checks [error] too, so a run that fails for another reason doesn't pass.
void expectFails(
  StepResult result, {
  required String error,
  List<String> writes = const [],
}) {
  expect(result.errors, contains(error));
  expect(result.exitCode, isNonZero);
  expect(result.writes, writes);
  expect(result.outputs, isEmpty);
}
