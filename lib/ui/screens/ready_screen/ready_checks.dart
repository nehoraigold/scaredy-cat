import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/background_warning_check.dart';
import 'package:scaredy_cat/application/haptic_check_controller.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/app_glyph.dart';
import 'package:scaredy_cat/ui/components/haptic_status_card.dart';
import 'package:scaredy_cat/ui/components/notification_status_card.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/secondary_action_size.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Ready's checks: the vibration card, the background warning card where
/// it applies, and Test vibration.
class ReadyChecks extends StatelessWidget {
  const ReadyChecks({super.key});

  static const testLabel = 'Test vibration';

  @override
  Widget build(BuildContext context) {
    final haptics = context.watch<HapticCheckController>();
    final notifications = context.watch<BackgroundWarningCheck>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.readyStackGap,
      children: [
        HapticStatusCard(
          status: haptics.status,
          onFelt: haptics.confirmFelt,
          onNotFelt: haptics.reportNotFelt,
        ),
        ?_notificationCard(notifications),
        SecondaryActionButton(
          label: testLabel,
          glyph: AppGlyph.vibrate,
          size: SecondaryActionSize.standalone,
          onPressed: haptics.canTest ? haptics.testVibration : null,
        ),
      ],
    );
  }

  // Hidden, gap included, until the first check answers, so the card never
  // flickers, and on platforms without background warnings.
  static Widget? _notificationCard(BackgroundWarningCheck check) {
    final access = check.access;
    if (access == null || access == BackgroundWarningAccess.unsupported) {
      return null;
    }
    return NotificationStatusCard(access: access, onTurnOn: check.request);
  }
}
