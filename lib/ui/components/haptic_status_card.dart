import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/haptic_check_status.dart';
import 'package:scaredy_cat/ui/components/haptic_status_message.dart';
import 'package:scaredy_cat/ui/components/secondary_action_button.dart';
import 'package:scaredy_cat/ui/components/secondary_action_size.dart';
import 'package:scaredy_cat/ui/components/status_card.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Says in words whether the phone can vibrate, and after a test asks the
/// user whether they felt it.
class HapticStatusCard extends StatelessWidget {
  const HapticStatusCard({
    required this.status,
    required this.onFelt,
    required this.onNotFelt,
    super.key,
  });

  static const feltLabel = 'I felt it';
  static const notFeltLabel = "I didn't";

  final HapticCheckStatus status;
  final VoidCallback onFelt;
  final VoidCallback onNotFelt;

  @override
  Widget build(BuildContext context) => StatusCard(
    message: HapticStatusMessage.of(status),
    stateKey: status,
    action: status == HapticCheckStatus.sent ? _answers() : null,
  );

  Widget _answers() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.statusAnswerGap,
    children: [_answer(feltLabel, onFelt), _answer(notFeltLabel, onNotFelt)],
  );

  static Widget _answer(String label, VoidCallback onPressed) => Expanded(
    child: SecondaryActionButton(
      label: label,
      onPressed: onPressed,
      size: SecondaryActionSize.inCard,
    ),
  );
}
