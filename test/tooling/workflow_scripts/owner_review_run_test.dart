import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';
import 'workflow_step_runner.dart';

const _editPr = 'gh pr edit 12 --repo ${AgentPipelineSteps.repository}';

final _context = AgentPipelineSteps.context(event: 'pull_request_review');

void main() {
  test("AC-10: the owner's review is allowed without asking GitHub", () async {
    final result = await runWorkflowStep(
      AgentPipelineSteps.countRounds(),
      context: _context,
      responses: const {},
    );

    expect(result.exitCode, 0);
    expect(
      result.log,
      "The owner requested changes, so the limit doesn't apply.\n",
    );
    expect(result.outputs, {'allowed': 'true'});
    expect(result.commands, isEmpty);
  });

  test("AC-11: the owner's review removes the labels, then adds "
      'changes-requested', () async {
    final result = await runWorkflowStep(
      AgentPipelineSteps.labelOwnerReview(),
      context: _context,
      responses: const {},
    );

    expect(result.exitCode, 0);
    expect(result.log, isEmpty);
    expect(result.commands, [
      '$_editPr --remove-label changes-requested,needs-human',
      '$_editPr --add-label changes-requested',
    ]);
  });
}
