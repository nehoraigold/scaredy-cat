import 'package:flutter_test/flutter_test.dart';

import 'design_gate_steps.dart';
import 'workflow_job.dart';

const _releaseClaim = 'Release the claim if a check failed';

WorkflowJob _agentJob(String name) =>
    WorkflowJob.read(DesignGateSteps.agentWorkflowPath, job: name);

// Only Actions can evaluate these expressions, so the tests pin their text.
void main() {
  final claim = _agentJob('claim');
  final check = claim.stepNamed(DesignGateSteps.checkApprovalName);

  test('a failed or blocking design check gives the agent no issue', () {
    expect(
      claim.outputs['number'],
      r"${{ steps.design.outcome != 'failure' && "
      "steps.design.outputs.blocked != 'true' && "
      "steps.claim.outputs.number || '' }}",
    );
    expect(check['id'], 'design');
    expect(claim.stepNamed('Claim next issue')['id'], 'claim');
  });

  test('no agent starts from a queue without an issue', () {
    expect(
      _agentJob('run').condition,
      startsWith(
        "!cancelled() && (inputs.queue_label == '' || "
        "needs.claim.outputs.number != '') && (",
      ),
    );
  });

  test('the check is skipped only without an issue or in needs-triage', () {
    expect(
      check['if'],
      "steps.claim.outputs.number != '' && "
      "inputs.queue_label != 'needs-triage'",
    );
  });

  test('a failed design check still releases the claim', () {
    final release = claim.stepNamed(_releaseClaim);

    expect(
      claim.stepNames,
      containsAllInOrder([DesignGateSteps.checkApprovalName, _releaseClaim]),
    );
    expect(release['if'], "failure() && steps.claim.outputs.number != ''");
    expect(release['run'], endsWith('--remove-label in-progress'));
  });
}
