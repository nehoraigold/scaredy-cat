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
import 'package:scaredy_cat/ui/components/warnings/warning_test_offer_card.dart';
import 'package:scaredy_cat/ui/navigation/routes/warning_test_route.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// What the viewer should know about warnings before starting a movie: that
/// the phone can't vibrate, that background warnings are off, or the one-time
/// offer to test them. With nothing to say it takes no space, its gap above
/// included.
class MovieWarningCards extends StatelessWidget {
  const MovieWarningCards({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = context.watch<BackgroundWarningCheck>();
    final cards = [
      if (context.read<HapticDevice>().isUnavailable) _unavailableCard,
      ?_notificationCard(notifications),
      if (_isOfferDue(context, notifications.access)) _offerCard(context),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.stackGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.stackGap,
        children: cards,
      ),
    );
  }

  static const _unavailableCard = StatusCard(
    message: HapticStatusMessage.unavailable,
    stateKey: HapticStatusMessage.unavailable,
  );

  // Hidden until the first check answers, so the card never flickers.
  static Widget? _notificationCard(BackgroundWarningCheck check) {
    final access = check.access;
    if (access == null || !access.isOff) return null;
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
