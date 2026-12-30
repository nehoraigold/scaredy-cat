import 'package:flutter_test/flutter_test.dart';

import 'claim_path.dart';
import 'claim_run.dart';
import 'queue_samples.dart';

const _openAgentPrs = QueueSamples.openAgentPrs;
const _pullRequest = QueueSamples.pullRequest;

final _readyIssue = QueueSamples.ready(5);

void main() {
  for (final path in ClaimPath.values) {
    for (final count in [3, 4]) {
      test('AC-13: $count open agent PRs stop a claim on the ${path.name} '
          'path', () async {
        final result = await path.run(
          [_readyIssue],
          wipLimit: '3',
          pullRequests: _openAgentPrs(count),
        );

        expectClaimsNothing(
          result,
          log:
              'WIP limit of 3 open agent PRs reached; '
              'leaving the queue alone.\n',
        );
      });
    }
  }

  test("AC-14: the owner's PRs and closed PRs don't count", () async {
    final result = await runClaim(
      [_readyIssue],
      wipLimit: '3',
      pullRequests: [
        ..._openAgentPrs(2),
        _pullRequest(200, author: 'the-owner'),
        _pullRequest(201, author: 'the-owner'),
        _pullRequest(202, state: 'CLOSED'),
        _pullRequest(203, state: 'MERGED'),
      ],
    );

    expectClaims(result, 5);
  });

  test('AC-15: with no limit, open agent PRs stop nothing', () async {
    final result = await runClaim([
      _readyIssue,
    ], pullRequests: _openAgentPrs(3));

    expectClaims(result, 5);
  });
}
