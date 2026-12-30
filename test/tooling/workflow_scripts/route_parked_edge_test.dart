import 'package:flutter_test/flutter_test.dart';

import 'claim_run.dart' show expectFails;
import 'queue_samples.dart';
import 'route_parked_run.dart';
import 'wip_samples.dart';

const _development = WipSamples.development;
const _issue = QueueSamples.issue;
const _parked = WipSamples.parked;

void main() {
  test('AC-23: with nothing open, the counts are 0', () async {
    expectCounts(await runRouteParked([]), wipLine());
  });

  for (final list in ['issue list', 'pr list']) {
    for (final eventIssue in [5, null]) {
      test('AC-24: a failed $list fails the '
          '${eventIssue == null ? 'sweep' : 'event run'}', () async {
        final result = await runRouteParked(
          [_parked(5)],
          eventIssue: eventIssue,
          failingCommands: {list},
        );

        expectFails(result, error: 'told to fail: $list');
      });
    }
  }

  test('AC-25: a failed edit fails the run and stops it', () async {
    final result = await runRouteParked(
      [_parked(5), _parked(6), _parked(7)],
      failingCommands: {'issue edit 6'},
    );

    expectFails(
      result,
      error: 'told to fail: issue edit 6',
      writes: [routeCommand(5, _development), routeCommand(6, _development)],
    );
  });

  test('AC-26: long, empty and missing bodies are all read', () async {
    final longBody = 'Why it matters.\n' * 2000;
    final result = await runRouteParked([
      WipSamples.blocker,
      for (var number = 20; number < 26; number++)
        _issue(number, labels: ['bug'], body: longBody),
      _issue(5, labels: [_development], body: '${longBody}Depends on: #1'),
      _issue(6, labels: [_development], body: null),
      _parked(7),
    ]);

    expect(longBody.length * 7, greaterThan(128 * 1024));
    expectRoutes(result, {7: _development});
    expect(result.log, startsWith(wipLine(developer: 1, waiting: 1)));
  });

  test('AC-27: the oldest issues and PRs of many are seen', () async {
    final result = await runRouteParked(
      [
        _parked(5),
        _issue(6, labels: ['needs-design']),
        for (var number = 20; number < 60; number++) _issue(number),
      ],
      pullRequests: [
        QueueSamples.pullRequest(7),
        for (var number = 60; number < 100; number++)
          QueueSamples.pullRequest(number, author: 'the-owner'),
      ],
    );

    expectRoutes(result, {5: _development});
    expect(result.log, startsWith(wipLine(developer: 1, design: 1)));
  });

  test('AC-28: the log has the counts from before, then what was '
      'routed', () async {
    final result = await runRouteParked([
      ...WipSamples.claimed(1),
      ...WipSamples.planning('needs-tech-plan', 1),
      _parked(5),
      _parked(6, stage: 'needs-tech-plan'),
    ]);

    expect(
      result.log,
      '${wipLine(developer: 1, techPlan: 1)}'
      'Routed issue #5 to ready-for-dev.\n'
      'Routed issue #6 to needs-tech-plan.\n',
    );
  });
}
