import 'package:flutter_test/flutter_test.dart';

import 'claim_path.dart';
import 'claim_run.dart';
import 'queue_samples.dart';

const _issue = QueueSamples.issue;
const _ready = QueueSamples.ready;

const _queueList = 'issue list --state open --label ${QueueSamples.queueLabel}';
const _readBody = 'issue view 5 --json body';
const _readAvailability = 'issue view 5 --json labels,state';
const _readDependency = 'issue view 3 --json state';

String _toldToFail(String command) => 'told to fail: $command';

void main() {
  for (final path in ClaimPath.values) {
    group('On the ${path.name} path,', () {
      test('AC-16: fails when the open PRs are unknown', () async {
        final result = await path.run(
          [_ready(5)],
          wipLimit: '3',
          failingCommands: {'pr list'},
        );

        expectFails(result, error: _toldToFail('pr list'));
      });

      test("AC-17: fails when the issue's body is unknown", () async {
        final result = await path.run(
          [_ready(5)],
          failingCommands: {_readBody},
        );

        expectFails(result, error: _toldToFail(_readBody));
      });

      for (final (name, body) in [
        ('the only dependency', 'Depends on: #3'),
        ('a dependency after a closed one', 'Depends on: #2, #3'),
      ]) {
        test('AC-18: fails when the state of $name is unknown', () async {
          final result = await path.run(
            [
              _issue(2, state: 'CLOSED'),
              _issue(3, state: 'CLOSED'),
              _ready(5, body: body),
            ],
            failingCommands: {_readDependency},
          );

          expectFails(result, error: _toldToFail(_readDependency));
        });
      }

      test("AC-18: fails when a dependency doesn't exist", () async {
        final result = await path.run([_ready(5, body: 'Depends on: #404')]);

        expectFails(result, error: 'no response for: issue view 404');
      });
    });
  }

  for (final (list, filter, readyPriority) in [
    ('P0', '--label P0', 'P1'),
    ('P1', '--label P1', 'P0'),
    ('P2', '--label P2', 'P0'),
    ('P3', '--label P3', 'P0'),
    ('unprioritized', '--limit', 'P0'),
  ]) {
    test('AC-19: fails when the $list list fails, although a $readyPriority '
        'issue is ready', () async {
      final failing = '$_queueList $filter';
      final result = await runClaim(
        [_ready(5, priority: readyPriority)],
        failingCommands: {failing},
      );

      expectFails(result, error: _toldToFail(failing));
    });
  }

  for (final (name, failing) in [
    ('body', _readBody),
    ('dependency', _readDependency),
    ('state', _readAvailability),
  ]) {
    test("AC-20: fails when the first candidate's $name is unknown, although "
        'a later one is ready', () async {
      final result = await runClaim(
        [
          _issue(3, state: 'CLOSED'),
          _ready(5, body: 'Depends on: #3'),
          _ready(9),
        ],
        failingCommands: {failing},
      );

      expectFails(result, error: _toldToFail(failing));
    });
  }

  test("AC-21: fails when the event issue's state is unknown", () async {
    final result = await ClaimPath.event.run(
      [_ready(5)],
      failingCommands: {_readAvailability},
    );

    expectFails(result, error: _toldToFail(_readAvailability));
  });

  test('AC-22: a failed claim fails the run and outputs nothing', () async {
    final result = await runClaim(
      [_ready(5)],
      failingCommands: {'issue edit 5'},
    );

    expectFails(
      result,
      error: _toldToFail('issue edit 5'),
      writes: [claimCommand(5)],
    );
  });
}
