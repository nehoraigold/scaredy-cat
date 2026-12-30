import 'package:flutter_test/flutter_test.dart';

import 'agent_run_samples.dart';
import 'retry_sweep.dart';
import 'run_query.dart';

const _run = AgentRunSamples.run;
const _openPr = AgentRunSamples.openPr;
const _review = RunQuery.review;

void main() {
  test('AC-24: a newer run on page 2 replaces a failed one', () async {
    final result = await runRetrySweep(
      runs: {
        _review: [_run(1)],
      },
      runsOnPage2: {
        _review: [_run(2, conclusion: 'success')],
      },
    );

    expectSweep(result, log: [skipLine(_review, 1, 'a newer run replaced it')]);
  });

  test("AC-24: re-runs a failed run that's only on page 2", () async {
    final result = await runRetrySweep(
      runs: {
        _review: [_run(1, conclusion: 'success')],
      },
      runsOnPage2: {
        _review: [_run(2)],
      },
    );

    expectSweep(result, log: [rerunLine(_review, 2)], reruns: [2]);
  });

  test('AC-25: asks only for the runs of the last 7 days', () async {
    final result = await runRetrySweep();

    expect(
      result.commands,
      contains('date -u -d 7 days ago +%Y-%m-%dT%H:%M:%SZ'),
    );
    expect(result.commands.where((command) => command.startsWith('gh api ')), [
      for (final query in RunQuery.values) endsWith(' ${query.request}'),
    ]);
  });

  test('AC-26: no runs means nothing to log or re-run', () async {
    expectSweep(await runRetrySweep(), log: []);
  });

  test('AC-26: with no open PRs, a failed run is skipped', () async {
    final result = await runRetrySweep(
      openPrs: const [],
      runs: {
        _review: [_run(1)],
      },
    );

    expectSweep(
      result,
      log: [skipLine(_review, 1, 'no open PR found for it', pr: '-')],
    );
  });

  for (final failing in [_review, RunQuery.labelFeedback, RunQuery.conflict]) {
    test('AC-28: a failed ${failing.workflow} query warns, and the other '
        'workflows are still checked', () async {
      final result = await runRetrySweep(
        openPrs: [
          _openPr(mergeable: 'CONFLICTING'),
          _openPr(number: 13, labels: ['changes-requested']),
        ],
        runs: {
          _review: [_run(1)],
          RunQuery.labelFeedback: [_run(2, pr: 13)],
          RunQuery.conflict: [AgentRunSamples.conflictRun(3)],
        },
        failingQueries: {failing},
      );
      final lines = {
        _review: rerunLine(_review, 1),
        RunQuery.labelFeedback: rerunLine(RunQuery.labelFeedback, 2, pr: 13),
        RunQuery.conflict: rerunLine(RunQuery.conflict, 3),
        failing: '::warning::Could not check ${failing.workflow}.',
      };
      final reruns = {
        _review: 1,
        RunQuery.labelFeedback: 2,
        RunQuery.conflict: 3,
      }..remove(failing);

      expectSweep(
        result,
        log: lines.values.toList(),
        reruns: reruns.values.toList(),
      );
    });
  }

  test('AC-29: a failed PR list fails the step and re-runs nothing', () async {
    final result = await runRetrySweep(
      runs: {
        _review: [_run(1)],
      },
      failingCommands: {'pr list'},
    );

    expect(result.exitCode, isNonZero);
    expect(result.log, isEmpty);
    expect(result.writes, isEmpty);
  });

  group('two PRs with a failed run each', () {
    final openPrs = [_openPr(), _openPr(number: 13)];
    final runs = {
      _review: [_run(1), _run(2, pr: 13)],
    };

    test('AC-22: are both re-run', () async {
      final result = await runRetrySweep(openPrs: openPrs, runs: runs);

      expectSweep(
        result,
        log: [rerunLine(_review, 1), rerunLine(_review, 2, pr: 13)],
        reruns: [1, 2],
      );
    });

    test('AC-27: a re-run that fails warns, and the next still runs', () async {
      final result = await runRetrySweep(
        openPrs: openPrs,
        runs: runs,
        failingCommands: {'run rerun 1'},
      );

      expectSweep(
        result,
        log: [
          '::warning::Could not re-run agent-review.yml run 1 (PR 12).',
          rerunLine(_review, 2, pr: 13),
        ],
        reruns: [1, 2],
      );
    });
  });
}
