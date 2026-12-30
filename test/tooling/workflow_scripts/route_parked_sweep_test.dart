import 'package:flutter_test/flutter_test.dart';

import 'queue_samples.dart';
import 'route_parked_run.dart';
import 'wip_samples.dart';

const _development = WipSamples.development;
const _parked = WipSamples.parked;
const _claimed = WipSamples.claimed;
const _planning = WipSamples.planning;
const _waiting = WipSamples.waiting;

void main() {
  for (final count in [0, 1]) {
    test('AC-16: with $count issues waiting, a parked one goes in', () async {
      final result = await runRouteParked([_parked(5), ..._waiting(count)]);

      expectRoutes(result, {5: _development});
    });
  }

  test('AC-16: with 2 issues waiting, a parked one stays', () async {
    expectRoutesNothing(await runRouteParked([_parked(5), ..._waiting(2)]));
  });

  test("AC-16: issues the developer can't pick up aren't waiting", () async {
    final result = await runRouteParked([
      _parked(5),
      ..._waiting(1),
      QueueSamples.ready(6, labels: ['in-progress']),
      ...WipSamples.heldBack(_development),
    ]);

    expectRoutes(result, {5: _development});
  });

  for (final (higher, lower) in [('P2', 'P3'), ('P3', null)]) {
    test('AC-17: $higher gets the only place before an older issue with '
        '${lower ?? 'no priority'}', () async {
      final result = await runRouteParked([
        ..._claimed(4),
        _parked(5, priority: lower),
        _parked(9, priority: higher),
      ]);

      expectRoutes(result, {9: _development});
    });
  }

  test('AC-17: the oldest of one priority gets the only place', () async {
    final result = await runRouteParked([
      ..._claimed(4),
      _parked(12),
      _parked(7),
      _parked(9),
    ]);

    expectRoutes(result, {7: _development});
  });

  for (final (stage, counted, routed) in [
    (_development, _claimed(1), [5, 6, 7, 8]),
    ('needs-design', _planning('needs-design', 1), [5, 6]),
  ]) {
    test('AC-18: parked issues fill $stage up to its cap', () async {
      final result = await runRouteParked([
        ...counted,
        for (var number = 5; number < 10; number++)
          _parked(number, stage: stage),
      ]);

      expectRoutes(result, {for (final number in routed) number: stage});
    });
  }

  test('AC-19: a full stage holds only its own issues, and a full developer '
      'cap holds all', () async {
    final issues = [
      ..._planning('needs-design', 3),
      _parked(5, stage: 'needs-design'),
      _parked(6, stage: 'needs-tech-plan', priority: 'P3'),
    ];

    expectRoutes(await runRouteParked(issues), {6: 'needs-tech-plan'});
    expectRoutesNothing(await runRouteParked([...issues, ..._claimed(5)]));
  });

  for (final (name, labels, body) in [
    ('needs-human', ['needs-human'], ''),
    ('blocked', ['blocked'], ''),
    ('claimed', ['in-progress'], ''),
    ('waiting on an open dependency', <String>[], 'Depends on: #1'),
  ]) {
    test('AC-20: the next parked issue takes the place of one that is '
        '$name', () async {
      final result = await runRouteParked([
        ..._claimed(4),
        WipSamples.blocker,
        _parked(5, labels: labels, body: body),
        _parked(6),
      ]);

      expectRoutes(result, {6: _development});
    });
  }

  test('AC-20: a parked issue goes in once its dependency closed', () async {
    final result = await runRouteParked([_parked(5, body: 'Depends on: #1')]);

    expectRoutes(result, {5: _development});
  });

  for (final labels in [
    ['P2'],
    for (final stage in [
      'needs-triage',
      'needs-platform',
      _development,
      ...WipSamples.planningStages,
    ])
      ['P2', 'parked:needs-design', stage],
  ]) {
    test('AC-21: an issue labeled ${labels.join(' and ')} is left '
        'alone', () async {
      final result = await runRouteParked([
        QueueSamples.issue(5, labels: labels),
      ]);

      expectRoutesNothing(result);
    });
  }

  test("AC-22: P0, P1 and platform issues don't wait for room, but a blocked "
      'P0 stays', () async {
    final result = await runRouteParked([
      ..._waiting(5),
      ...WipSamples.allPlanning(3),
      _parked(5, priority: 'P0', labels: ['blocked']),
      _parked(6, stage: 'needs-design', labels: ['platform']),
      _parked(7, priority: 'P1'),
      _parked(8, priority: 'P0'),
    ]);

    expectRoutes(result, {8: _development, 7: _development, 6: 'needs-design'});
  });
}
