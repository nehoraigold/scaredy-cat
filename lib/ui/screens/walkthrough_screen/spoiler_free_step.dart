import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/components/cards/divided_card.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/walkthrough_step_layout.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// The walkthrough's last step: the real Spoiler-free setting, and where to
/// find it later.
class SpoilerFreeStep extends StatelessWidget {
  const SpoilerFreeStep({super.key});

  static const hint =
      'Change it any time in ${SettingsScreen.heading} › '
      '${GeneralArea.title}.';

  @override
  Widget build(BuildContext context) => WalkthroughStepLayout(
    step: WalkthroughStep.spoilerFree,
    content: [
      const SettingsSaveErrorCard(),
      const Padding(
        padding: EdgeInsets.only(top: AppSpacing.lg),
        child: DividedCard(children: [SpoilerFreeRow()]),
      ),
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.hintTop),
        child: Text(
          hint,
          textAlign: TextAlign.center,
          style: AppContentTypography.hint.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    ],
  );
}
