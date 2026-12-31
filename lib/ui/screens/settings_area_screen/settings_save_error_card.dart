import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/settings/settings_save_status.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/status/status_card.dart';
import 'package:scaredy_cat/ui/components/status/status_message.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// Above the sections while the last settings change failed to save, with a
/// section heading's space above it. It fades in and out, instantly with
/// reduce-motion.
class SettingsSaveErrorCard extends StatelessWidget {
  const SettingsSaveErrorCard({super.key});

  static const message = StatusMessage(
    AppGlyph.scareWarning,
    "Couldn't save that setting. Try again.",
    isWarning: true,
  );

  @override
  Widget build(BuildContext context) {
    final hasFailed = context.watch<SettingsSaveStatus>().hasFailed;
    return AnimatedSwitcher(
      duration: AppMotion.duration(context, AppMotion.fade),
      child: hasFailed ? _card() : const SizedBox.shrink(),
    );
  }

  // AnimatedSwitcher drops an outgoing child whose key matches the incoming
  // one, so without its own key the card would vanish instead of fading.
  Widget _card() => const Padding(
    key: ValueKey(message),
    padding: EdgeInsets.only(top: AppSpacing.headingTop),
    child: StatusCard(message: message, stateKey: message),
  );
}
