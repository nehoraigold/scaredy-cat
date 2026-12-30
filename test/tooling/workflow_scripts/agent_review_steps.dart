import 'agent_pipeline_steps.dart';
import 'reviewer.dart';
import 'workflow_step.dart';

/// The merge gate of the agent review, read from the real workflow file.
abstract final class AgentReviewSteps {
  static const workflowPath = '.github/workflows/agent-review.yml';
  static const gateJob = 'require-reviews';
  static const requireStartedName = "Fail if a reviewer didn't start";
  static const requireApprovalsName = 'Fail unless every reviewer approved';

  /// Every value `touches_ui` can have. It's empty when the changed files
  /// couldn't be read.
  static const touchesUiValues = ['true', 'false', ''];

  static const _startedVariables = {
    Reviewer.qa: 'QA_STARTED',
    Reviewer.architect: 'ARCHITECTURE_STARTED',
    Reviewer.designer: 'DESIGN_STARTED',
  };

  static WorkflowStep requireStarted() => _read(requireStartedName);

  static WorkflowStep requireApprovals() => _read(requireApprovalsName);

  /// The values Actions would fill in for PR 12, with [touchesUi] one of
  /// [touchesUiValues]. A reviewer in neither set was skipped. One in [blocked]
  /// ran, but the protected-path check stopped it.
  static Map<String, String> gateContext({
    required String touchesUi,
    Set<Reviewer> started = const {},
    Set<Reviewer> blocked = const {},
  }) => {
    ...AgentPipelineSteps.context(event: 'pull_request'),
    'BY_OWNER': 'false',
    'TOUCHES_UI': touchesUi,
    for (final MapEntry(key: reviewer, value: variable)
        in _startedVariables.entries)
      variable: switch (reviewer) {
        _ when started.contains(reviewer) => 'true',
        _ when blocked.contains(reviewer) => 'false',
        _ => '',
      },
  };

  static WorkflowStep _read(String name) =>
      WorkflowStep.read(workflowPath, job: gateJob, name: name);
}
