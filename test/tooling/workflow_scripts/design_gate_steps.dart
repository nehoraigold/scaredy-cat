import 'agent_pipeline_steps.dart';
import 'timeline_events.dart';
import 'workflow_step.dart';

/// The steps that keep unapproved UI from being planned or built, read from the
/// real workflow files.
abstract final class DesignGateSteps {
  static const agentWorkflowPath = '.github/workflows/agent.yml';
  static const checkApprovalName = 'Check design approval';

  static WorkflowStep checkApproval() => WorkflowStep.read(
    agentWorkflowPath,
    job: 'claim',
    name: checkApprovalName,
  );

  static WorkflowStep signOff() => WorkflowStep.read(
    '.github/workflows/agent-resume.yml',
    job: 'resume',
    name: 'Sign off an approved design',
  );

  /// The values Actions would fill in when issue 12 is claimed from [queue].
  static Map<String, String> checkContext({required String queue}) => {
    ..._context,
    'ISSUE': '12',
    'QUEUE_LABEL': queue,
    'OWNER': TimelineEvents.owner,
  };

  /// The values Actions would fill in for the comment [reply] on issue 12,
  /// which has `design-signed-off-with-changes` if [hasSignOffWithChanges].
  static Map<String, String> signOffContext({
    required String reply,
    bool hasSignOffWithChanges = false,
  }) => {
    ..._context,
    'NUMBER': '12',
    'REPLY': reply,
    'HAS_SIGN_OFF_WITH_CHANGES': '$hasSignOffWithChanges',
  };

  static const _context = {
    'GH_TOKEN': 'dummy-token',
    'GITHUB_REPOSITORY': AgentPipelineSteps.repository,
  };
}
