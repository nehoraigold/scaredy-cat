import 'package:flutter_test/flutter_test.dart';

import 'design_gate_steps.dart';
import 'workflow_job.dart';

void main() {
  test('a missing job fails, naming it', () {
    expect(
      () => WorkflowJob.read(DesignGateSteps.agentWorkflowPath, job: 'missing'),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('No job "missing"'),
        ),
      ),
    );
  });
}
