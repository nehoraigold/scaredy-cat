import 'package:flutter_test/flutter_test.dart';

import 'queue_samples.dart';
import 'route_parked_run.dart';
import 'step_result.dart';
import 'wip_samples.dart';

const _development = WipSamples.development;
const _claimed = WipSamples.claimed;
const _parked = WipSamples.parked;
const _planning = WipSamples.planning;

/// Runs for [issue], which was just parked, next to [others].
Future<StepResult> _park(
  Map<String, Object?> issue,
  List<Map<String, Object?>> others,
) => runRouteParked([issue, ...others], eventIssue: issue['number']! as int);

void main() {
  for (final priority in ['P2', 'P3', null]) {
    test('AC-7: an issue with priority $priority goes in below the developer '
        'cap and stays at it', () async {
      final issue = _parked(5, priority: priority);

      expectRoutes(await _park(issue, _claimed(4)), {5: _development});
      expectRoutesNothing(await _park(issue, _claimed(5)));
    });
  }

  test('AC-8: a full developer cap also holds an issue headed to an empty '
      'planning stage', () async {
    final result = await _park(_parked(5, stage: 'needs-design'), _claimed(5));

    expectRoutesNothing(result);
  });

  test("AC-9: full planning stages and needs-human issues don't hold an issue "
      'headed to the developer', () async {
    final result = await _park(_parked(5), [
      ..._claimed(4),
      ...WipSamples.allPlanning(3),
      for (var i = 0; i < 6; i++)
        QueueSamples.issue(800 + i, labels: [_development, 'needs-human']),
    ]);

    expectRoutes(result, {5: _development});
  });

  for (final stage in WipSamples.planningStages) {
    final issue = _parked(5, stage: stage);

    test('AC-10: only its own full stage holds an issue headed to '
        '$stage', () async {
      final othersFull = [
        for (final other in WipSamples.planningStages)
          ..._planning(other, other == stage ? 2 : 3),
      ];

      expectRoutes(await _park(issue, _planning(stage, 2)), {5: stage});
      expectRoutes(await _park(issue, othersFull), {5: stage});
      expectRoutesNothing(await _park(issue, _planning(stage, 3)));
    });
  }

  for (final (stage, counted) in [
    (_development, _claimed(4)),
    ('needs-tech-plan', _planning('needs-tech-plan', 2)),
  ]) {
    test('AC-11: issues nobody can work on take no room in $stage', () async {
      final result = await _park(_parked(5, stage: stage), [
        ...counted,
        ...WipSamples.heldBack(stage),
      ]);

      expectRoutes(result, {5: stage});
    });
  }

  for (final priority in ['P0', 'P1']) {
    for (final stage in [_development, 'needs-test-plan']) {
      test('AC-12: a $priority goes into $stage although every cap is '
          'full', () async {
        final result = await _park(
          _parked(5, stage: stage, priority: priority),
          [..._claimed(5), ...WipSamples.allPlanning(3)],
        );

        expectRoutes(result, {5: stage});
      });
    }
  }

  test('AC-13: only the issue just parked goes in', () async {
    final result = await _park(_parked(5, priority: 'P3'), [
      _parked(3, priority: 'P0'),
      _parked(4),
      ...WipSamples.waiting(2),
    ]);

    expectRoutes(result, {5: _development});
  });

  test('AC-14: an issue with an open dependency goes in', () async {
    final result = await _park(_parked(5, body: 'Depends on: #1'), [
      WipSamples.blocker,
    ]);

    expectRoutes(result, {5: _development});
  });

  for (final (name, issues) in [
    ('was closed', <Map<String, Object?>>[]),
    (
      'lost its parked label',
      [
        QueueSamples.issue(5, labels: ['P2']),
      ],
    ),
    (
      'has two parked labels',
      [
        _parked(5, labels: ['parked:needs-design']),
      ],
    ),
  ]) {
    test('AC-15: an issue that $name stays as it is', () async {
      expectRoutesNothing(await runRouteParked(issues, eventIssue: 5));
    });
  }

  test('AC-29: of two issues parked for the last place, the first gets '
      'it', () async {
    final first = await _park(_parked(5), [..._claimed(4), _parked(6)]);
    final second = await _park(_parked(6), [
      ..._claimed(4),
      QueueSamples.ready(5),
    ]);

    expectRoutes(first, {5: _development});
    expectRoutesNothing(second);
  });
}
