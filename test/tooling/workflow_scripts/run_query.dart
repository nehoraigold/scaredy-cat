import 'agent_pipeline_steps.dart';
import 'fake_date.dart';

/// The lists of runs the retry sweep asks GitHub for, in its order.
enum RunQuery {
  review('agent-review.yml', 'pull_request'),
  labelFeedback('agent-pipeline.yml', 'pull_request'),
  ownerFeedback('agent-pipeline.yml', 'pull_request_review'),
  conflict('agent-fix-conflicts.yml', 'workflow_dispatch');

  const RunQuery(this.workflow, this.event);

  final String workflow;
  final String event;

  String get request =>
      'repos/${AgentPipelineSteps.repository}/actions/workflows/$workflow/runs'
      '?event=$event&created=%3E%3D$fakeDate&per_page=100';
}
