import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';
import 'agent_run_samples.dart';
import 'run_query.dart';
import 'step_result.dart';
import 'workflow_step_runner.dart';

/// What one query answers, by query.
typedef RunsByQuery = Map<RunQuery, List<Object?>>;

/// Runs the retry sweep over [openPrs] (one default PR if null) and [runs],
/// which [runsOnPage2] continues. A query in [failingQueries] fails.
Future<StepResult> runRetrySweep({
  RunsByQuery runs = const {},
  RunsByQuery runsOnPage2 = const {},
  List<Object?>? openPrs,
  Set<RunQuery> failingQueries = const {},
  Set<String> failingCommands = const {},
}) => runWorkflowStep(
  AgentPipelineSteps.retryFailedRuns(),
  context: AgentPipelineSteps.context(event: 'schedule'),
  responses: {
    'pr list': [
      openPrs ?? [AgentRunSamples.openPr()],
    ],
    for (final query in RunQuery.values)
      if (!failingQueries.contains(query))
        query.request: [
          {'workflow_runs': runs[query] ?? const <Object?>[]},
          {'workflow_runs': runsOnPage2[query] ?? const <Object?>[]},
        ],
  },
  failingCommands: failingCommands,
);

/// Checks the whole log, so an unexpected warning fails too, and that exactly
/// the runs in [reruns] were re-run.
void expectSweep(
  StepResult result, {
  required List<String> log,
  List<int> reruns = const [],
}) {
  expect(result.exitCode, 0);
  expect(result.log, log.map((line) => '$line\n').join());
  expect(result.writes, [
    for (final id in reruns)
      'gh run rerun $id --repo ${AgentPipelineSteps.repository} --failed',
  ]);
}

String rerunLine(RunQuery query, int id, {int pr = 12}) =>
    'Re-ran the failed jobs of ${query.workflow} run $id (PR $pr).';

/// [pr] is `-` when the run matches no open PR.
String skipLine(RunQuery query, int id, String reason, {String pr = '12'}) =>
    'Skipped ${query.workflow} run $id (PR $pr): $reason.';
