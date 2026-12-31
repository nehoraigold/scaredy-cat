import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/warnings/background_warning_check.dart';
import 'package:scaredy_cat/application/warnings/warning_test_offer.dart';
import 'package:scaredy_cat/application/warnings/warning_test_offer_dismissal.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/haptics/haptic_device.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/domain/warnings/warning_destination.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/warnings/haptic_status_message.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_card.dart';
import 'package:scaredy_cat/ui/navigation/routes/warning_test_route.dart';
import 'package:scaredy_cat/ui/screens/ready_screen/warning_test_offer_card.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Ready's checks: the vibration card where the phone can't vibrate, the
/// background warning card where it applies, and the one-time offer to test
/// background warnings.
class ReadyChecks extends StatelessWidget {
  const ReadyChecks({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = context.watch<BackgroundWarningCheck>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.readyStackGap,
      children: [
        if (context.read<HapticDevice>().isUnavailable) _unavailableCard,
        ?_notificationCard(notifications),
        if (_isOfferDue(context, notifications.access)) _offerCard(context),
      ],
    );
  }

  static const _unavailableCard = StatusCard(
    message: HapticStatusMessage.unavailable,
    stateKey: HapticStatusMessage.unavailable,
  );

  // Hidden, gap included, until the first check answers, so the card never
  // flickers, and on platforms without background warnings.
  static Widget? _notificationCard(BackgroundWarningCheck check) {
    final access = check.access;
    if (access == null || access == BackgroundWarningAccess.unsupported) {
      return null;
    }
    return NotificationStatusCard(access: access, onTurnOn: check.request);
  }

  static bool _isOfferDue(
    BuildContext context,
    BackgroundWarningAccess? access,
  ) => WarningTestOffer.isDue(
    destination: context.read<WarningDestination>(),
    access: access,
    result: context.watch<WarningTestResultPreference>().result,
    isDismissed: context.watch<WarningTestOfferDismissal>().isDismissed,
  );

  static Widget _offerCard(BuildContext context) => WarningTestOfferCard(
    onTest: () => WarningTestRoute.open(context),
    onNotNow: () =>
        unawaited(context.read<WarningTestOfferDismissal>().dismiss()),
  );
}
