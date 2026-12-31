import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/warnings/warning_test_controller.dart';
import 'package:scaredy_cat/application/warnings/warning_test_step.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';
import 'package:scaredy_cat/ui/components/buttons/primary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The test screen's buttons at [step], stacked at the bottom: the primary
/// one first. Start has none until a test can be sent.
class WarningTestActions extends StatelessWidget {
  const WarningTestActions({
    required this.step,
    required this.canSend,
    required this.destination,
    required this.test,
    required this.onDone,
    super.key,
  });

  final WarningTestStep step;

  /// Whether notifications are allowed, so Start can send a test.
  final bool canSend;
  final WarningDestination destination;
  final WarningTestController test;
  final VoidCallback onDone;

  static const sendLabel = 'Send test warning';
  static const cancelLabel = 'Cancel test';
  static const yesOnPhoneLabel = 'Yes, on my phone';
  static const yesOnWatchLabel = 'Yes, on my watch';
  static const yesLabel = 'Yes';
  static const noLabel = "No, I didn't feel it";
  static const doneLabel = 'Done';
  static const testAgainLabel = 'Test again';
  static const tryAgainLabel = 'Try again';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.dockGap,
    children: _buttons(),
  );

  List<Widget> _buttons() => switch (step) {
    WarningTestStep.start => [if (canSend) _primary(sendLabel, _send)],
    WarningTestStep.waiting => [_secondary(cancelLabel, _cancel)],
    WarningTestStep.question => _answers(),
    WarningTestStep.felt => [_primary(doneLabel, onDone)],
    WarningTestStep.notFelt => [
      _primary(testAgainLabel, _send),
      _secondary(doneLabel, onDone),
    ],
    WarningTestStep.appWasOpen ||
    WarningTestStep.cameBackEarly ||
    WarningTestStep.sendFailed => [_primary(tryAgainLabel, _send)],
  };

  List<Widget> _answers() => [
    if (destination == WarningDestination.phoneOrWatch) ...[
      _primary(yesOnPhoneLabel, _answer(WarningTestResult.feltOnPhone)),
      _secondary(yesOnWatchLabel, _answer(WarningTestResult.feltOnWatch)),
    ] else
      _primary(yesLabel, _answer(WarningTestResult.feltOnPhone)),
    _secondary(noLabel, _answer(WarningTestResult.notFelt)),
  ];

  void _send() => unawaited(test.send());

  void _cancel() => unawaited(test.cancel());

  VoidCallback _answer(WarningTestResult result) =>
      () => unawaited(test.answer(result));

  static Widget _primary(String label, VoidCallback onPressed) =>
      PrimaryActionButton(label: label, onPressed: onPressed);

  // Regular, not the mockup's 54 dp size, because every button
  // here is at least 56 dp tall (the design spec and AC-37 of #356).
  static Widget _secondary(String label, VoidCallback onPressed) =>
      SecondaryActionButton(label: label, onPressed: onPressed);
}
