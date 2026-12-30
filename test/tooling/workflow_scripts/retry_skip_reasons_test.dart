import 'package:flutter_test/flutter_test.dart';

import 'agent_run_samples.dart';
import 'retry_sweep.dart';
import 'run_query.dart';

const _run = AgentRunSamples.run;
const _conflictRun = AgentRunSamples.conflictRun;
const _openPr = AgentRunSamples.openPr;

final _conflicting = _openPr(mergeable: 'CONFLICTING');
final _fromFork = _openPr(isFromFork: true, mergeable: 'CONFLICTING');

/// Declares a test that the failed [run] is skipped for [reason] while [openPr]
/// is the only open PR. The log names the run's PR as [loggedPr].
void _testSkip(
  String name, {
  required RunQuery query,
  required Map<String, Object?> run,
  required Map<String, Object?> openPr,
  required String reason,
  String loggedPr = '12',
}) => test(name, () async {
  final result = await runRetrySweep(
    openPrs: [openPr],
    runs: {
      query: [run],
    },
  );

  expectSweep(result, log: [skipLine(query, 1, reason, pr: loggedPr)]);
});

void main() {
  for (final (name, query, run, openPr, loggedPr) in [
    ('a branch with no PR', RunQuery.review, _run(1, pr: 99), _openPr(), '-'),
    (
      "a fork's run on a branch named like an open PR's",
      RunQuery.review,
      _run(1, headRepository: 'outsider/app'),
      _openPr(),
      '-',
    ),
    (
      "a branch that matches only a fork's PR",
      RunQuery.review,
      _run(1),
      _fromFork,
      '-',
    ),
    (
      'a conflict run whose title names no PR',
      RunQuery.conflict,
      _conflictRun(1, title: 'Agent fix conflicts'),
      _conflicting,
      '-',
    ),
    (
      "a conflict run for a PR that isn't open",
      RunQuery.conflict,
      _conflictRun(1, title: 'Agent fix conflicts: PR #99'),
      _conflicting,
      '99',
    ),
  ]) {
    _testSkip(
      'AC-13: skips $name',
      query: query,
      run: run,
      openPr: openPr,
      reason: 'no open PR found for it',
      loggedPr: loggedPr,
    );
  }

  _testSkip(
    "AC-14: skips a conflict run for a fork's PR",
    query: RunQuery.conflict,
    run: _conflictRun(1),
    openPr: _fromFork,
    reason: 'the PR comes from a fork',
  );

  _testSkip(
    'AC-18: skips a review of an older commit',
    query: RunQuery.review,
    run: _run(1, commit: AgentRunSamples.olderCommit),
    openPr: _openPr(),
    reason: 'the PR has newer commits',
  );

  _testSkip(
    'AC-30: skips a review of a PR that a reviewer sent back',
    query: RunQuery.review,
    run: _run(1),
    openPr: _openPr(labels: ['changes-requested']),
    reason: 'a reviewer requested changes',
  );

  for (final query in [RunQuery.labelFeedback, RunQuery.ownerFeedback]) {
    _testSkip(
      'AC-19: skips feedback already addressed (${query.event})',
      query: query,
      run: _run(1),
      openPr: _openPr(),
      reason: 'the PR no longer has changes-requested',
    );

    _testSkip(
      'AC-20: skips feedback while the PR waits for the owner '
      '(${query.event})',
      query: query,
      run: _run(1),
      openPr: _openPr(labels: ['changes-requested', 'needs-human']),
      reason: 'the PR is waiting for the owner (needs-human)',
    );
  }

  for (final mergeable in ['MERGEABLE', 'UNKNOWN']) {
    _testSkip(
      'AC-21: skips a conflict run for a PR reported as $mergeable',
      query: RunQuery.conflict,
      run: _conflictRun(1),
      openPr: _openPr(mergeable: mergeable),
      reason: 'the PR is not reported as conflicting ($mergeable)',
    );
  }
}
