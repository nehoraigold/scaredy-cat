import 'package:flutter_test/flutter_test.dart';

import 'agent_review_steps.dart';
import 'gate_expectations.dart';
import 'reviewer.dart';
import 'step_result.dart';
import 'workflow_step_runner.dart';

final _everyone = Reviewer.values.toSet();

Future<StepResult> _check({
  required String touchesUi,
  required Set<Reviewer> started,
  Set<Reviewer> blocked = const {},
}) => runWorkflowStep(
  AgentReviewSteps.requireStarted(),
  context: AgentReviewSteps.gateContext(
    touchesUi: touchesUi,
    started: started,
    blocked: blocked,
  ),
  responses: const {},
);

void _expectNames(StepResult result, String reviewers) => expectGateFails(
  result,
  "These reviewers didn't start, so nobody reviewed their part of this "
  'commit: $reviewers. ',
);

void main() {
  for (final touchesUi in AgentReviewSteps.touchesUiValues) {
    final setup = 'with touches_ui "$touchesUi"';

    test('#418 AC-2: passes when everyone started, $setup', () async {
      expectGatePasses(await _check(touchesUi: touchesUi, started: _everyone));
    });

    for (final (id, reviewer, name) in [
      ('AC-3', Reviewer.qa, 'QA'),
      ('AC-4', Reviewer.architect, 'architect'),
    ]) {
      test("#418 $id: fails when only $name didn't start, $setup", () async {
        final started = _everyone.difference({reviewer});

        _expectNames(
          await _check(touchesUi: touchesUi, started: started),
          name,
        );
      });
    }
  }

  for (final touchesUi in ['true', '']) {
    test("#418 AC-5: fails when only the designer didn't start, with "
        'touches_ui "$touchesUi"', () async {
      final result = await _check(
        touchesUi: touchesUi,
        started: {Reviewer.qa, Reviewer.architect},
      );

      _expectNames(result, 'designer');
    });
  }

  test('#418 AC-5: passes without a designer when no UI changed', () async {
    final result = await _check(
      touchesUi: 'false',
      started: {Reviewer.qa, Reviewer.architect},
    );

    expectGatePasses(result);
  });

  test('#418 AC-6: names everyone when nobody started', () async {
    _expectNames(
      await _check(touchesUi: '', started: {}),
      'QA architect designer',
    );
  });

  for (final (reviewer, name) in [
    (Reviewer.qa, 'QA'),
    (Reviewer.architect, 'architect'),
    (Reviewer.designer, 'designer'),
  ]) {
    test('#418 AC-7: fails when $name was blocked', () async {
      final result = await _check(
        touchesUi: 'true',
        started: _everyone.difference({reviewer}),
        blocked: {reviewer},
      );

      _expectNames(result, name);
    });
  }
}
