import 'workflow_step.dart';

/// The guardrail steps of the agent pipeline, read from the real workflow file.
abstract final class AgentPipelineSteps {
  static const workflowPath = '.github/workflows/agent-pipeline.yml';
  static const repository = 'owner/app';

  static WorkflowStep labelOwnerReview() =>
      _read('review-round-cap', 'Label the PR when the owner requests changes');

  static WorkflowStep countRounds() =>
      _read('review-round-cap', 'Count review rounds');

  static WorkflowStep retryFailedRuns() =>
      _read('retry-failed-runs', 'Re-run failed agent runs on open PRs');

  static WorkflowStep routeParkedIssues() =>
      _read('route-parked', 'Route parked issues');

  /// The values Actions would fill in for a run about PR 12.
  static Map<String, String> context({required String event}) => {
    'GH_TOKEN': 'dummy-token',
    'GITHUB_REPOSITORY': repository,
    'GITHUB_EVENT_NAME': event,
    'PR': '12',
  };

  static WorkflowStep _read(String job, String name) =>
      WorkflowStep.read(workflowPath, job: job, name: name);
}
