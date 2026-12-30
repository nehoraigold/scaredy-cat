import 'package:flutter_test/flutter_test.dart';

import 'agent_pipeline_steps.dart';
import 'step_result.dart';
import 'timeline_events.dart';
import 'workflow_step_runner.dart';

const _repository = AgentPipelineSteps.repository;

final _agentRound = TimelineEvents.agentRound;
final _ownerReview = TimelineEvents.ownerReview;
final _threeRounds = List.filled(3, _agentRound);

Future<StepResult> _countRounds(
  List<Object?> timeline, {
  List<Object?> page2 = const [],
}) => runWorkflowStep(
  AgentPipelineSteps.countRounds(),
  context: AgentPipelineSteps.context(event: 'pull_request'),
  responses: {
    'repos/$_repository/issues/12/timeline': [timeline, page2],
  },
);

void _expectAllowed(StepResult result, {required int round}) {
  expect(result.exitCode, 0);
  expect(result.log, 'PR #12 is on review round $round of 3.\n');
  expect(result.outputs, {'allowed': 'true'});
  expect(result.writes, isEmpty);
}

void _expectBlocked(StepResult result, {required int round}) {
  expect(result.exitCode, 0);
  expect(result.log, 'PR #12 is on review round $round of 3.\n');
  expect(result.outputs, {'allowed': 'false'});
  expect(result.writes, [
    'gh pr edit 12 --repo $_repository --add-label needs-human',
    allOf(
      startsWith('gh pr comment 12 --repo $_repository --body '),
      contains('Review round limit reached ($round of 3).'),
    ),
  ]);
}

void main() {
  test('AC-4: 2 agent rounds are below the limit', () async {
    final result = await _countRounds([_agentRound, _agentRound]);

    _expectAllowed(result, round: 2);
  });

  for (final rounds in [3, 4]) {
    test('AC-5: $rounds agent rounds reach the limit', () async {
      final result = await _countRounds(List.filled(rounds, _agentRound));

      _expectBlocked(result, round: rounds);
    });
  }

  group('AC-6: only additions of changes-requested count:', () {
    final twoRoundsAndNoise = [
      TimelineEvents.commented('changes-requested'),
      _agentRound,
      TimelineEvents.unlabeled('changes-requested'),
      TimelineEvents.labeled('qa-approved'),
      _agentRound,
      TimelineEvents.labeled('needs-human'),
      TimelineEvents.unlabeled('changes-requested'),
      TimelineEvents.unlabeled('qa-approved'),
    ];

    test('other events are ignored', () async {
      _expectAllowed(await _countRounds(twoRoundsAndNoise), round: 2);
    });

    test("a person's addition is a round too", () async {
      final result = await _countRounds([
        ...twoRoundsAndNoise,
        TimelineEvents.labeled('changes-requested', by: TimelineEvents.owner),
      ]);

      _expectBlocked(result, round: 3);
    });
  });

  group("AC-7: the owner's review starts a new count", () {
    test('before the agent rounds', () async {
      final result = await _countRounds([_ownerReview, ..._threeRounds]);

      _expectBlocked(result, round: 3);
    });

    test('between agent rounds', () async {
      final result = await _countRounds([
        ..._threeRounds,
        _ownerReview,
        _agentRound,
        _agentRound,
      ]);

      _expectAllowed(result, round: 2);
    });

    test('after the agent rounds', () async {
      final result = await _countRounds([..._threeRounds, _ownerReview]);

      _expectAllowed(result, round: 0);
    });
  });

  for (final remover in [TimelineEvents.owner, TimelineEvents.automation]) {
    final released = TimelineEvents.unlabeled('needs-human', by: remover);

    test('AC-8: needs-human removed by $remover starts a new count', () async {
      final result = await _countRounds([
        ..._threeRounds,
        released,
        _agentRound,
      ]);

      _expectAllowed(result, round: 1);
    });

    test('AC-8: needs-human removed last by $remover leaves 0', () async {
      final result = await _countRounds([..._threeRounds, released]);

      _expectAllowed(result, round: 0);
    });
  }

  test('AC-9: rounds add up across timeline pages', () async {
    final result = await _countRounds(
      [_agentRound, _agentRound],
      page2: [_agentRound],
    );

    _expectBlocked(result, round: 3);
  });

  test('AC-9: a reset on page 2 clears the rounds of page 1', () async {
    final result = await _countRounds(
      _threeRounds,
      page2: [TimelineEvents.unlabeled('needs-human'), _agentRound],
    );

    _expectAllowed(result, round: 1);
  });
}
