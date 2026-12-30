import 'step_result.dart';
import 'workflow_step.dart';
import 'workflow_step_runner.dart';

/// Runs [script] as the only `run:` step of a workflow, to test the fakes.
Future<StepResult> runInlineScript(
  String script, {
  Map<String, List<Object?>> responses = const {},
  Set<String> failingCommands = const {},
  bool hasCheckout = false,
}) => runWorkflowStep(
  WorkflowStep.parse(
    'jobs: {try: {steps: [${hasCheckout ? _checkout : ''}'
    '{name: Try, run: ${_quoted(script)}}]}}',
    job: 'try',
    name: 'Try',
  ),
  context: {'GH_TOKEN': 'dummy-token'},
  responses: responses,
  failingCommands: failingCommands,
);

const _checkout = '{uses: actions/checkout@v7}, ';

String _quoted(String script) => "'${script.replaceAll("'", "''")}'";
