import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';
import 'design_gate_steps.dart';
import 'step_result.dart';
import 'workflow_step_runner.dart';

const _repository = AgentPipelineSteps.repository;

/// Runs the design approval check on issue 12, and the two ways it can end.
abstract final class DesignCheck {
  static const timelineRequest = 'repos/$_repository/issues/12/timeline';
  static const editIssue = 'gh issue edit 12 --repo $_repository';
  static const _defaultQueue = 'needs-tech-plan';

  static Future<StepResult> run(
    List<Object?> timeline, {
    List<Object?> page2 = const [],
    String queue = _defaultQueue,
    Set<String> failingCommands = const {},
  }) => runWorkflowStep(
    DesignGateSteps.checkApproval(),
    context: DesignGateSteps.checkContext(queue: queue),
    responses: {
      timelineRequest: [timeline, page2],
    },
    failingCommands: failingCommands,
  );

  static void expectPasses(StepResult result) {
    expect(result.exitCode, 0);
    expect(result.outputs, isEmpty);
    expect(result.writes, isEmpty);
  }

  static void expectSentBack(
    StepResult result, {
    String queue = _defaultQueue,
  }) {
    expect(result.exitCode, 0);
    expect(result.outputs, {'blocked': 'true'});
    expect(result.writes, [
      '$editIssue --add-label needs-human,needs-design',
      '$editIssue --remove-label $queue,in-progress',
      allOf(
        startsWith(
          'gh issue comment 12 --repo $_repository '
          '--body **[Automation] Needs human:**',
        ),
        contains('`$queue`'),
      ),
    ]);
  }
}
