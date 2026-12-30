import 'package:flutter_test/flutter_test.dart';

import 'agent_run_samples.dart';
import 'retry_sweep.dart';
import 'run_query.dart';

const _run = AgentRunSamples.run;
const _conflictRun = AgentRunSamples.conflictRun;
const _openPr = AgentRunSamples.openPr;

const _noOpenPr = 'no open PR found for it';
const _replaced = 'a newer run replaced it';

final _sentBack = _openPr(labels: ['changes-requested']);

void main() {
  group('AC-12: re-runs a failed run', () {
    for (final (query, pr, run) in [
      (RunQuery.review, _openPr(labels: ['needs-human']), _run(1)),
      (
        RunQuery.labelFeedback,
        _sentBack,
        _run(1, commit: AgentRunSamples.olderCommit),
      ),
      (
        RunQuery.ownerFeedback,
        _sentBack,
        _run(1, commit: AgentRunSamples.olderCommit),
      ),
      (RunQuery.conflict, _openPr(mergeable: 'CONFLICTING'), _conflictRun(1)),
    ]) {
      test('of ${query.workflow} (${query.event})', () async {
        final result = await runRetrySweep(
          openPrs: [pr],
          runs: {
            query: [
              [run],
            ],
          },
        );

        expectSweep(result, log: [rerunLine(query, 1)], reruns: [1]);
      });
    }
  });

  group('skips', () {
    final fromFork = _openPr(isFromFork: true, mergeable: 'CONFLICTING');

    for (final (name, query, openPr, run, pr, reason) in [
      (
        'AC-13: a branch with no open PR',
        RunQuery.review,
        _openPr(),
        _run(1, pr: 99),
        '-',
        _noOpenPr,
      ),
      (
        "AC-13: a fork's run on a branch named like an open PR's",
        RunQuery.review,
        _openPr(),
        _run(1, headRepository: 'outsider/app'),
        '-',
        _noOpenPr,
      ),
      (
        "AC-13: a branch that matches only a fork's PR",
        RunQuery.review,
        fromFork,
        _run(1),
        '-',
        _noOpenPr,
      ),
      (
        'AC-13: a conflict run whose title names no PR',
        RunQuery.conflict,
        _openPr(mergeable: 'CONFLICTING'),
        _conflictRun(1, title: 'Agent fix conflicts'),
        '-',
        _noOpenPr,
      ),
      (
        "AC-13: a conflict run for a PR that isn't open",
        RunQuery.conflict,
        _openPr(mergeable: 'CONFLICTING'),
        _conflictRun(1, title: 'Agent fix conflicts: PR #99'),
        '99',
        _noOpenPr,
      ),
      (
        "AC-14: a conflict run for a fork's PR",
        RunQuery.conflict,
        fromFork,
        _conflictRun(1),
        '12',
        'the PR comes from a fork',
      ),
      (
        'AC-18: a review of an older commit',
        RunQuery.review,
        _openPr(),
        _run(1, commit: AgentRunSamples.olderCommit),
        '12',
        'the PR has newer commits',
      ),
      for (final query in [RunQuery.labelFeedback, RunQuery.ownerFeedback]) ...[
        (
          'AC-19: feedback already addressed (${query.event})',
          query,
          _openPr(),
          _run(1),
          '12',
          'the PR no longer has changes-requested',
        ),
        (
          'AC-20: feedback on a PR that waits for the owner (${query.event})',
          query,
          _openPr(labels: ['changes-requested', 'needs-human']),
          _run(1),
          '12',
          'the PR is waiting for the owner (needs-human)',
        ),
      ],
      for (final mergeable in ['MERGEABLE', 'UNKNOWN'])
        (
          'AC-21: a conflict run for a PR reported as $mergeable',
          RunQuery.conflict,
          _openPr(mergeable: mergeable),
          _conflictRun(1),
          '12',
          'the PR is not reported as conflicting ($mergeable)',
        ),
    ]) {
      test(name, () async {
        final result = await runRetrySweep(
          openPrs: [openPr],
          runs: {
            query: [
              [run],
            ],
          },
        );

        expectSweep(result, log: [skipLine(query, 1, reason, pr: pr)]);
      });
    }
  });

  group('AC-15: a failed run', () {
    for (final newer in ['success', null, 'failure']) {
      test(
        'is replaced by a newer one that is ${newer ?? 'running'}',
        () async {
          final result = await runRetrySweep(
            runs: {
              RunQuery.review: [
                [
                  _run(2),
                  _run(3, conclusion: newer),
                  _run(1, conclusion: null),
                ],
              ],
            },
          );
          final isRetried = newer == 'failure';

          expectSweep(
            result,
            log: [
              skipLine(RunQuery.review, 2, _replaced),
              if (isRetried) rerunLine(RunQuery.review, 3),
            ],
            reruns: [if (isRetried) 3],
          );
        },
      );
    }

    test('is not replaced by a newer skipped one', () async {
      final result = await runRetrySweep(
        runs: {
          RunQuery.review: [
            [_run(2, conclusion: 'skipped'), _run(1)],
          ],
        },
      );

      expectSweep(result, log: [rerunLine(RunQuery.review, 1)], reruns: [1]);
    });
  });

  for (final (failed, newer) in [
    (RunQuery.labelFeedback, RunQuery.ownerFeedback),
    (RunQuery.ownerFeedback, RunQuery.labelFeedback),
  ]) {
    test('AC-16: a newer ${newer.event} run replaces a failed '
        '${failed.event} one', () async {
      final result = await runRetrySweep(
        openPrs: [_sentBack],
        runs: {
          failed: [
            [_run(1)],
          ],
          newer: [
            [_run(2, conclusion: 'success')],
          ],
        },
      );

      expectSweep(result, log: [skipLine(failed, 1, _replaced)]);
    });
  }

  for (final (attempt, line, reruns) in [
    (3, rerunLine(RunQuery.review, 1), [1]),
    (
      4,
      skipLine(RunQuery.review, 1, 'it reached the cap of 3 retries'),
      <int>[],
    ),
  ]) {
    test('AC-17: attempt $attempt against the cap of 3 retries', () async {
      final result = await runRetrySweep(
        runs: {
          RunQuery.review: [
            [_run(1, attempt: attempt)],
          ],
        },
      );

      expectSweep(result, log: [line], reruns: reruns);
    });
  }

  for (final conclusion in ['success', 'cancelled', 'skipped', null]) {
    test('AC-23: ignores a run that is ${conclusion ?? 'running'}', () async {
      final result = await runRetrySweep(
        runs: {
          RunQuery.review: [
            [_run(1, conclusion: conclusion)],
          ],
        },
      );

      expectSweep(result, log: []);
    });
  }
}
