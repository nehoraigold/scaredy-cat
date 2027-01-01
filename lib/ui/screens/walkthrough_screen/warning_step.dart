import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/application/walkthrough/warning_trial.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_size.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/haptic_status_message.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/walkthrough_step_layout.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The walkthrough's first step: what a warning is, with a button that gives
/// one, or a word that this phone can't.
class WarningStep extends StatelessWidget {
  const WarningStep(this.trial, {super.key});

  static const untried = StatusMessage(
    AppGlyph.vibrate,
    "Try it now, so you'll know it in the dark.",
  );
  static const tried = StatusMessage(
    AppGlyph.vibrate,
    "Feel nothing? Check vibration in your phone's settings.",
  );
  static const tryLabel = 'Try a warning';

  final WarningTrial trial;

  @override
  Widget build(BuildContext context) => WalkthroughStepLayout(
    step: WalkthroughStep.warning,
    cat: LogoExpression.normal,
    content: [
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: trial.isAvailable ? _tryCard() : _unavailableCard(),
      ),
    ],
  );

  // The same key before and after the first try, so only the words fade and
  // the button keeps its focus.
  Widget _tryCard() => StatusCard(
    message: trial.hasTried ? tried : untried,
    stateKey: tryLabel,
    action: SecondaryActionButton(
      label: tryLabel,
      onPressed: trial.tryWarning,
      size: SecondaryActionSize.inCard,
    ),
  );

  static Widget _unavailableCard() => const StatusCard(
    message: HapticStatusMessage.unavailable,
    stateKey: HapticStatusMessage.unavailable,
  );
}
