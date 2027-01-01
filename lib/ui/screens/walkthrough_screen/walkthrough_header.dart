import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/components/glass/glass_icon_button.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/screens/walkthrough_screen/step_progress.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The top of the walkthrough: Back, when there is a step to go back to, and
/// the progress at the end. It's as tall with Back as without.
class WalkthroughHeader extends StatelessWidget {
  const WalkthroughHeader({
    required this.step,
    required this.onBack,
    super.key,
  });

  final WalkthroughStep step;

  /// Null shows no Back.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSizes.backButton,
    child: Row(children: [?_back(context), const Spacer(), StepProgress(step)]),
  );

  Widget? _back(BuildContext context) => switch (onBack) {
    final VoidCallback onBack => GlassIconButton(
      glyph: AppGlyph.back,
      dimension: AppSizes.backButton,
      semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onBack,
    ),
    null => null,
  };
}
