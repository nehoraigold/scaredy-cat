import 'package:flutter_test/flutter_test.dart';

import 'agent_run_samples.dart';
import 'retry_sweep.dart';
import 'run_query.dart';

const _run = AgentRunSamples.run;
const _openPr = AgentRunSamples.openPr;
const _review = RunQuery.review;
const _replaced = 'a newer run replaced it';

final _sentBack = _openPr(labels: ['changes-requested']);
final _olderCommitRun = _run(1, commit: AgentRunSamples.olderCommit);

void main() {
  for (final (query, pr, run) in [
    (_review, _openPr(labels: ['needs-human']), _run(1)),
    (RunQuery.labelFeedback, _sentBack, _olderCommitRun),
    (RunQuery.ownerFeedback, _sentBack, _olderCommitRun),
    (
      RunQuery.conflict,
      _openPr(mergeable: 'CONFLICTING'),
      AgentRunSamples.conflictRun(1),
    ),
  ]) {
    test('AC-12: re-runs a failed run of ${query.workflow} '
        '(${query.event})', () async {
      final result = await runRetrySweep(
        openPrs: [pr],
        runs: {
          query: [run],
        },
      );

      expectSweep(result, log: [rerunLine(query, 1)], reruns: [1]);
    });
  }

  for (final newer in ['success', null]) {
    test('AC-15: a newer run that is ${newer ?? 'running'} replaces a failed '
        'one, whatever their order', () async {
      final result = await runRetrySweep(
        runs: {
          _review: [
            _run(2),
            _run(3, conclusion: newer),
            _run(1, conclusion: 'success'),
          ],
        },
      );

      expectSweep(result, log: [skipLine(_review, 2, _replaced)]);
    });
  }

  test('AC-15: of several failed runs, only the newest is re-run', () async {
    final result = await runRetrySweep(
      runs: {
        _review: [_run(2), _run(3), _run(1)],
      },
    );

    expectSweep(
      result,
      log: [
        skipLine(_review, 2, _replaced),
        rerunLine(_review, 3),
        skipLine(_review, 1, _replaced),
      ],
      reruns: [3],
    );
  });

  test('AC-15: a newer skipped run replaces nothing', () async {
    final result = await runRetrySweep(
      runs: {
        _review: [_run(2, conclusion: 'skipped'), _run(1)],
      },
    );

    expectSweep(result, log: [rerunLine(_review, 1)], reruns: [1]);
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
          failed: [_run(1)],
          newer: [_run(2, conclusion: 'success')],
        },
      );

      expectSweep(result, log: [skipLine(failed, 1, _replaced)]);
    });
  }

  test('AC-17: attempt 3 is re-run', () async {
    final result = await runRetrySweep(
      runs: {
        _review: [_run(1, attempt: 3)],
      },
    );

    expectSweep(result, log: [rerunLine(_review, 1)], reruns: [1]);
  });

  test('AC-17: attempt 4 has used its 3 retries', () async {
    final result = await runRetrySweep(
      runs: {
        _review: [_run(1, attempt: 4)],
      },
    );

    expectSweep(
      result,
      log: [skipLine(_review, 1, 'it reached the cap of 3 retries')],
    );
  });

  for (final conclusion in ['success', 'cancelled', 'skipped', null]) {
    test('AC-23: ignores a run that is ${conclusion ?? 'running'}', () async {
      final result = await runRetrySweep(
        runs: {
          _review: [_run(1, conclusion: conclusion)],
        },
      );

      expectSweep(result, log: []);
    });
  }
}
