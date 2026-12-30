import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';
import 'timeline_events.dart';
import 'workflow_step_runner.dart';

const _timeline = 'repos/${AgentPipelineSteps.repository}/issues/12/timeline';

void main() {
  for (final (failure, pages) in [
    ('the first page', [failedPage]),
    (
      'a later page',
      [
        [TimelineEvents.agentRound, TimelineEvents.agentRound],
        failedPage,
      ],
    ),
  ]) {
    test('a timeline query that fails on $failure fails the step and allows '
        'no round', () async {
      final result = await runWorkflowStep(
        AgentPipelineSteps.countRounds(),
        context: AgentPipelineSteps.context(event: 'pull_request'),
        responses: {_timeline: pages},
      );

      expect(result.errors, contains('failed page of: $_timeline'));
      expect(result.exitCode, isNonZero);
      expect(result.log, isEmpty);
      expect(result.outputs, isEmpty);
      expect(result.writes, isEmpty);
    });
  }
}
