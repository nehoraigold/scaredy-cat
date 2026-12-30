import 'package:flutter_test/flutter_test.dart';

import 'agent_review_steps.dart';
import 'agent_run_samples.dart';
import 'gate_expectations.dart';
import 'reviewer.dart';
import 'step_result.dart';
import 'workflow_step_runner.dart';

const _labelRequest = 'pr view 12';
const _changesRequested = 'changes-requested';

final _approvals = [
  for (final reviewer in Reviewer.values) reviewer.approvalLabel,
];

/// Runs the check on a PR with [labels] that every reviewer started on.
Future<StepResult> _check(
  List<String> labels, {
  String touchesUi = 'true',
  Set<String> failingCommands = const {},
}) => runWorkflowStep(
  AgentReviewSteps.requireApprovals(),
  context: AgentReviewSteps.gateContext(
    touchesUi: touchesUi,
    started: Reviewer.values.toSet(),
  ),
  responses: {
    _labelRequest: [AgentRunSamples.openPr(labels: labels)],
  },
  failingCommands: failingCommands,
);

void _expectMissing(StepResult result, String labels) =>
    expectGateFails(result, 'These approvals are missing: $labels. ');

void _expectChangesRequested(StepResult result) =>
    expectGateFails(result, 'A reviewer requested changes. ');

List<String> _approvalsWithout(String label) =>
    _approvals.where((approval) => approval != label).toList();

void main() {
  for (final touchesUi in AgentReviewSteps.touchesUiValues) {
    final setup = 'with touches_ui "$touchesUi"';

    test('#418 AC-8: passes with every approval, $setup', () async {
      expectGatePasses(await _check(_approvals, touchesUi: touchesUi));
    });

    for (final (id, label) in [
      ('AC-10', 'qa-approved'),
      ('AC-11', 'arch-approved'),
    ]) {
      test('#418 $id: fails when only $label is missing, $setup', () async {
        final result = await _check(
          _approvalsWithout(label),
          touchesUi: touchesUi,
        );

        _expectMissing(result, label);
      });
    }

    test('#418 AC-14: $_changesRequested outweighs every approval, '
        '$setup', () async {
      _expectChangesRequested(
        await _check([..._approvals, _changesRequested], touchesUi: touchesUi),
      );
    });
  }

  test('#418 AC-9: needs no design approval when no UI changed', () async {
    expectGatePasses(
      await _check(['qa-approved', 'arch-approved'], touchesUi: 'false'),
    );
  });

  for (final touchesUi in ['true', '']) {
    test('#418 AC-12: fails when only design-approved is missing, with '
        'touches_ui "$touchesUi"', () async {
      final result = await _check(
        _approvalsWithout('design-approved'),
        touchesUi: touchesUi,
      );

      _expectMissing(result, 'design-approved');
    });
  }

  for (final (touchesUi, missing) in [
    ('true', 'qa-approved arch-approved design-approved'),
    ('false', 'qa-approved arch-approved'),
  ]) {
    test('#418 AC-13: names every approval an unlabeled PR needs, with '
        'touches_ui "$touchesUi"', () async {
      _expectMissing(await _check([], touchesUi: touchesUi), missing);
    });
  }

  test('#418 AC-14: $_changesRequested is the reason, not the missing '
      'approvals', () async {
    _expectChangesRequested(await _check([_changesRequested]));
  });

  test("#418 AC-15: a label that only looks like an approval doesn't "
      'count', () async {
    final result = await _check([
      'not-qa-approved',
      'qa-approved-old',
      ..._approvalsWithout('qa-approved'),
    ]);

    _expectMissing(result, 'qa-approved');
  });

  test("#418 AC-15: unrelated labels don't matter", () async {
    expectGatePasses(
      await _check(['$_changesRequested-old', 'platform', ..._approvals, 'P2']),
    );
  });

  test('#418 AC-16: a failed label request fails without judging', () async {
    final result = await _check(_approvals, failingCommands: {_labelRequest});

    expect(result.exitCode, isNonZero);
    expect(result.errors, contains('told to fail: $_labelRequest'));
    expect(result.log, isEmpty);
    expect(result.writes, isEmpty);
  });
}
