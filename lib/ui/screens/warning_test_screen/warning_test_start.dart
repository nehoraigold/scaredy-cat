import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/warnings/warning_test_controller.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_card.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_steps_card.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_warning_test_layout.dart';
import 'package:scaredy_cat/ui/theme/app_warning_test_typography.dart';

/// The test's first step: what it checks, how to run it, and the Focus
/// note. While notifications are off, the card that turns them on or says
/// they're blocked, since the test can't be sent then.
class WarningTestStart extends StatelessWidget {
  const WarningTestStart({
    required this.access,
    required this.onTurnOn,
    super.key,
  });

  /// Null while the permission is still being read.
  final BackgroundWarningAccess? access;
  final VoidCallback onTurnOn;

  static const intro =
      'Check that you will feel a warning with your phone locked.';
  static final steps = [
    'Tap ${WarningTestActions.sendLabel}.',
    'Lock your phone.',
    'Wait about ${WarningTestController.delay.inSeconds} seconds.',
  ];
  static const note =
      'Silent mode is fine. Focus or Do Not Disturb must be off.';

  static const _introPadding = EdgeInsets.fromLTRB(
    AppSpacing.instructionInset,
    AppSpacing.instructionTop,
    AppSpacing.instructionInset,
    AppSpacing.instructionBottom,
  );

  static const _notePadding = EdgeInsets.fromLTRB(
    AppWarningTestLayout.noteSide,
    AppWarningTestLayout.noteTop,
    AppWarningTestLayout.noteSide,
    0,
  );

  /// The access in which no test can be sent, so Start shows its card.
  static const blockedAccess = {
    BackgroundWarningAccess.notRequested,
    BackgroundWarningAccess.denied,
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: _introPadding,
        child: Text(
          intro,
          style: AppContentTypography.instruction.copyWith(
            color: AppSurfaceColors.instruction,
          ),
        ),
      ),
      WarningTestStepsCard(steps),
      Padding(
        padding: _notePadding,
        child: Text(
          note,
          style: AppWarningTestTypography.note.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      ?_notificationCard(),
    ],
  );

  Widget? _notificationCard() {
    final access = this.access;
    if (access == null || !blockedAccess.contains(access)) return null;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sectionGap),
      child: NotificationStatusCard(access: access, onTurnOn: onTurnOn),
    );
  }
}
