import 'agent_pipeline_steps.dart';
import 'reviewer.dart';
import 'workflow_step.dart';

/// The checks that follow an agent's session, read from the real workflow file.
abstract final class AgentRunSteps {
  static const workflowPath = '.github/workflows/agent.yml';
  static const job = 'run';
  static const requireVerdictName = 'Require a verdict';

  static WorkflowStep requireVerdict() =>
      WorkflowStep.read(workflowPath, job: job, name: requireVerdictName);

  /// The values Actions would fill in when [reviewer] reviewed PR 12.
  static Map<String, String> verdictContext(Reviewer reviewer) => {
    ...AgentPipelineSteps.context(event: 'pull_request'),
    'ROLE': reviewer.role,
    'APPROVAL_LABEL': reviewer.approvalLabel,
  };
}
