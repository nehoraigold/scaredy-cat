import 'package:flutter_test/flutter_test.dart';

import 'queue_samples.dart';
import 'route_parked_run.dart';

const _issue = QueueSamples.issue;
const _pullRequest = QueueSamples.pullRequest;

void main() {
  for (final (labels, line) in [
    (['ready-for-dev'], wipLine(developer: 1, waiting: 1)),
    (['ready-for-dev', 'in-progress'], wipLine(developer: 1)),
    (['in-progress'], wipLine(developer: 1)),
    (['in-progress', 'needs-test-plan'], wipLine(testPlan: 1)),
    (['in-progress', 'needs-triage'], wipLine()),
    (['in-progress', 'parked:ready-for-dev'], wipLine()),
  ]) {
    test('AC-5: an issue labeled ${labels.join(' and ')} counts only where '
        'the work is', () async {
      final result = await runRouteParked([_issue(5, labels: labels)]);

      expectCounts(result, line);
    });
  }

  for (final (name, claimed, pullRequest, developer) in [
    ('an agent PR and its issue', [5], _pullRequest(100, closes: [5]), 1),
    (
      "the owner's PR and its issue",
      [5],
      _pullRequest(100, author: 'the-owner', closes: [5]),
      0,
    ),
    ('an agent PR with no issue', <int>[], _pullRequest(100), 1),
    (
      'an agent PR that closes two issues',
      [5, 6],
      _pullRequest(100, closes: [5, 6]),
      1,
    ),
  ]) {
    test('AC-5: the developer count for $name is $developer', () async {
      final result = await runRouteParked(
        [
          for (final number in claimed) _issue(number, labels: ['in-progress']),
        ],
        pullRequests: [pullRequest],
      );

      expectCounts(result, wipLine(developer: developer));
    });
  }

  for (final label in ['needs-human', 'blocked']) {
    test('AC-5: an open agent PR counts when its issue is $label', () async {
      final result = await runRouteParked(
        [
          _issue(5, labels: ['in-progress', label]),
        ],
        pullRequests: [
          _pullRequest(100, closes: [5]),
        ],
      );

      expectCounts(result, wipLine(developer: 1));
    });
  }
}
