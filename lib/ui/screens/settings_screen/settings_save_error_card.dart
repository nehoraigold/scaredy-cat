import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings_save_status.dart';
import 'package:scaredy_cat/ui/components/status_card.dart';
import 'package:scaredy_cat/ui/components/status_message.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Above the sections while the last settings change failed to save. It
/// fades in and out, instantly with reduce-motion.
class SettingsSaveErrorCard extends StatelessWidget {
  const SettingsSaveErrorCard({super.key});

  static const message = StatusMessage(
    Icons.error_outline_rounded,
    "Couldn't save that setting. Try again.",
    isWarning: true,
  );

  @override
  Widget build(BuildContext context) {
    final hasFailed = context.watch<SettingsSaveStatus>().hasFailed;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : AppMotion.fade,
      child: hasFailed ? _card() : const SizedBox.shrink(),
    );
  }

  // AnimatedSwitcher drops an outgoing child whose key matches the incoming
  // one, so without its own key the card would vanish instead of fading.
  Widget _card() => const Padding(
    key: ValueKey(message),
    padding: EdgeInsets.only(bottom: AppSpacing.stackGap),
    child: StatusCard(message: message, stateKey: message),
  );
}
