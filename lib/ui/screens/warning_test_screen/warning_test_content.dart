import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/warnings/warning_test_step.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/domain/warnings/warning_test_result.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/things_to_check.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_cat_message.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_countdown.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_messages.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_start.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// What the test screen shows above its buttons at [step], as one live
/// region, so a new step is heard once. It takes its values rather than
/// reading them, so a step fading out keeps showing that step.
class WarningTestContent extends StatelessWidget {
  const WarningTestContent({
    required this.step,
    required this.destination,
    required this.access,
    required this.onTurnOn,
    this.secondsLeft = 0,
    this.givenAnswer = WarningTestResult.notTested,
    super.key,
  });

  final WarningTestStep step;
  final WarningDestination destination;

  /// Null while the permission is still being read.
  final BackgroundWarningAccess? access;
  final VoidCallback onTurnOn;
  final int secondsLeft;
  final WarningTestResult givenAnswer;

  static const questionTitle = 'Did you feel the test warning?';
  static const questionDetail =
      'Your answer shows in Settings, so you know which device buzzes.';
  static const feltTitle = "You're set";
  static const feltOnPhone =
      'You will feel warnings on your phone while it is locked.';
  static const feltOnWatch =
      'You will feel warnings on your watch while your phone is locked.';

  @override
  Widget build(BuildContext context) =>
      Semantics(container: true, liveRegion: true, child: _content());

  Widget _content() => switch (step) {
    WarningTestStep.start => WarningTestStart(
      access: access,
      onTurnOn: onTurnOn,
    ),
    WarningTestStep.waiting => WarningTestCountdown(secondsLeft: secondsLeft),
    WarningTestStep.question => const WarningTestCatMessage(
      expression: LogoExpression.confused,
      title: questionTitle,
      detail: questionDetail,
    ),
    WarningTestStep.felt => WarningTestCatMessage(
      expression: LogoExpression.happy,
      title: feltTitle,
      detail: givenAnswer == WarningTestResult.feltOnWatch
          ? feltOnWatch
          : feltOnPhone,
    ),
    WarningTestStep.notFelt => _notFelt(),
    WarningTestStep.appWasOpen => _status(WarningTestMessages.appWasOpen),
    WarningTestStep.cameBackEarly => _status(WarningTestMessages.cameBackEarly),
    WarningTestStep.sendFailed => _status(WarningTestMessages.sendFailed),
  };

  Widget _notFelt() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _status(WarningTestMessages.notFelt),
      ThingsToCheck(destination),
    ],
  );

  static Widget _status(StatusMessage message) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sectionGap),
    child: StatusCard(message: message, stateKey: message),
  );
}
