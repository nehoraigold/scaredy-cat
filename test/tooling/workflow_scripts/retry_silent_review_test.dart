import 'package:flutter_test/flutter_test.dart';

import 'agent_run_samples.dart';
import 'retry_sweep.dart';
import 'run_query.dart';

const _run = AgentRunSamples.run;
const _openPr = AgentRunSamples.openPr;
const _review = RunQuery.review;

void main() {
  for (final (name, labels) in [
    ('no labels', <String>[]),
    ("only another reviewer's approval", ['arch-approved']),
  ]) {
    test('#416 AC-9: re-runs a failed review of a PR with $name', () async {
      final result = await runRetrySweep(
        openPrs: [_openPr(labels: labels)],
        runs: {
          _review: [_run(1)],
        },
      );

      expectSweep(result, log: [rerunLine(_review, 1)], reruns: [1]);
    });
  }

  for (final (name, attempt, labels, reason) in [
    (
      'AC-10: the retry cap comes before the wait for the owner',
      4,
      ['needs-human'],
      'it reached the cap of 3 retries',
    ),
    (
      'AC-11: skips a review while the PR waits for the owner',
      1,
      ['needs-human'],
      'the PR is waiting for the owner (needs-human)',
    ),
    (
      'AC-12: requested changes come before the wait for the owner',
      1,
      ['needs-human', 'changes-requested'],
      'a reviewer requested changes',
    ),
  ]) {
    test('#416 $name', () async {
      final result = await runRetrySweep(
        openPrs: [_openPr(labels: labels)],
        runs: {
          _review: [_run(1, attempt: attempt)],
        },
      );

      expectSweep(result, log: [skipLine(_review, 1, reason)]);
    });
  }

  test("#416 AC-13: a conflict fix doesn't wait for the owner", () async {
    final result = await runRetrySweep(
      openPrs: [
        _openPr(labels: ['needs-human'], mergeable: 'CONFLICTING'),
      ],
      runs: {
        RunQuery.conflict: [AgentRunSamples.conflictRun(1)],
      },
    );

    expectSweep(result, log: [rerunLine(RunQuery.conflict, 1)], reruns: [1]);
  });
}
