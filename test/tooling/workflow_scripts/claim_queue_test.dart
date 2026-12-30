import 'package:flutter_test/flutter_test.dart';

import 'claim_run.dart';
import 'queue_samples.dart';

const _issue = QueueSamples.issue;
const _ready = QueueSamples.ready;

void main() {
  test('AC-1: claims a ready issue', () async {
    expectClaims(await runClaim([_ready(5)]), 5);
  });

  test('AC-6: passes over older issues that are held back', () async {
    final result = await runClaim([
      _issue(3),
      _ready(5, priority: 'P1', body: 'Depends on: #3'),
      _ready(6, priority: 'P1', labels: ['blocked']),
      _ready(9, priority: 'P1'),
    ]);

    expectClaims(result, 9);
  });

  for (final (higher, lower) in [
    ('P0', 'P1'),
    ('P1', 'P2'),
    ('P2', 'P3'),
    ('P3', null),
  ]) {
    test('AC-7: claims $higher before an older issue with '
        '${lower ?? 'no priority'}', () async {
      final result = await runClaim([
        _ready(5, priority: lower),
        _ready(9, priority: higher),
      ]);

      expectClaims(result, 9);
    });
  }

  for (final priority in ['P1', null]) {
    test('AC-8: claims the oldest of two issues with '
        '${priority ?? 'no priority'}', () async {
      final result = await runClaim([
        _ready(12, priority: priority),
        _ready(7, priority: priority),
      ]);

      expectClaims(result, 7);
    });
  }

  test('AC-9: ignores other queues, whatever their priority', () async {
    final result = await runClaim([
      _issue(5, labels: ['needs-design', 'P0']),
      _ready(9),
    ]);

    expectClaims(result, 9);
  });

  test('AC-10: the issue of the event goes before the queue', () async {
    final result = await runClaim([
      _ready(5, priority: 'P0'),
      _ready(9, priority: 'P3'),
    ], eventIssue: 9);

    expectClaims(result, 9);
  });

  for (final (name, issues) in [
    ('an empty queue', <Map<String, Object?>>[]),
    (
      'a queue that waits on open dependencies',
      [
        _issue(3),
        _ready(5, body: 'Depends on: #3'),
        _ready(9, body: 'Depends on: #5'),
      ],
    ),
  ]) {
    test('AC-11: claims nothing from $name', () async {
      expectClaimsNothing(await runClaim(issues));
    });
  }

  for (final (name, current) in [
    ('claimed', _ready(5, priority: 'P1', labels: ['in-progress'])),
    ('closed', _ready(5, priority: 'P1', state: 'CLOSED')),
  ]) {
    test('AC-12: passes over an issue that was $name after GitHub listed '
        'it', () async {
      final result = await runClaim(
        [current, _ready(9)],
        listed: [
          _ready(5, priority: 'P1'),
          _ready(9),
        ],
      );

      expectClaims(result, 9);
    });
  }
}
