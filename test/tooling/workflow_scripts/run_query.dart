import 'agent_pipeline_steps.dart';

/// The lists of runs the retry sweep asks GitHub for, in its order.
enum RunQuery {
  review('agent-review.yml', 'pull_request'),
  labelFeedback('agent-pipeline.yml', 'pull_request'),
  ownerFeedback('agent-pipeline.yml', 'pull_request_review'),
  conflict('agent-fix-conflicts.yml', 'workflow_dispatch');

  const RunQuery(this.workflow, this.event);

  /// What `fake_bin/date` prints.
  static const _since = '2026-01-01T00:00:00Z';

  final String workflow;
  final String event;

  String get request =>
      'repos/${AgentPipelineSteps.repository}/actions/workflows/$workflow/runs'
      '?event=$event&created=%3E%3D$_since&per_page=100';
}
