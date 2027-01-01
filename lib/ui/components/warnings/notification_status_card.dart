import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/buttons/secondary_action_size.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/warnings/notification_status_message.dart';

/// Says in words that the phone won't warn while the app is hidden, and until
/// the viewer has been asked, offers to turn that on. Shows nothing where
/// background warnings are on or the platform has none.
class NotificationStatusCard extends StatelessWidget {
  const NotificationStatusCard({
    required this.access,
    required this.onTurnOn,
    super.key,
  });

  final BackgroundWarningAccess access;
  final VoidCallback onTurnOn;

  @override
  Widget build(BuildContext context) {
    final message = NotificationStatusMessage.of(access);
    if (message == null) return const SizedBox.shrink();
    return StatusCard(
      message: message,
      stateKey: access,
      action: access == BackgroundWarningAccess.notRequested
          ? SecondaryActionButton(
              label: NotificationStatusMessage.turnOnLabel,
              onPressed: onTurnOn,
              size: SecondaryActionSize.inCard,
            )
          : null,
    );
  }
}
