import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';
import 'step_result.dart';
import 'workflow_step_runner.dart';

/// Runs the `Route parked issues` step, which executes the real script: for
/// [eventIssue] right after it was parked, or as a sweep if it's null.
Future<StepResult> runRouteParked(
  List<Map<String, Object?>> issues, {
  int? eventIssue,
  List<Map<String, Object?>> pullRequests = const [],
  Set<String> failingCommands = const {},
}) => runWorkflowStep(
  AgentPipelineSteps.routeParkedIssues(),
  context: {
    ...AgentPipelineSteps.context(
      event: eventIssue == null ? 'schedule' : 'issues',
    ),
    'EVENT_ISSUE': '${eventIssue ?? ''}',
  },
  responses: {
    'issue list': [issues],
    'pr list': [pullRequests],
  },
  failingCommands: failingCommands,
);

/// The log line with the counts from before the run routed anything.
String wipLine({
  int developer = 0,
  int waiting = 0,
  int design = 0,
  int techPlan = 0,
  int testPlan = 0,
}) =>
    'WIP: developer $developer/5 ($waiting waiting), needs-design $design/3, '
    'needs-tech-plan $techPlan/3, needs-test-plan $testPlan/3\n';

String routeCommand(int issue, String stage) =>
    'gh issue edit $issue --add-label $stage --remove-label parked:$stage';

/// Checks that exactly the issues in [stages] were routed, in that order.
void expectRoutes(StepResult result, Map<int, String> stages) {
  expect(result.exitCode, 0, reason: result.errors);
  expect(result.writes, [
    for (final MapEntry(key: issue, value: stage) in stages.entries)
      routeCommand(issue, stage),
  ]);
  expect(result.outputs, {'routed': 'true'});
}

/// Checks the whole log, for a run with nothing to route.
void expectCounts(StepResult result, String line) {
  expectRoutesNothing(result);
  expect(result.log, line);
}

void expectRoutesNothing(StepResult result) {
  expect(result.exitCode, 0, reason: result.errors);
  expect(result.writes, isEmpty);
  expect(result.outputs, isEmpty);
}
