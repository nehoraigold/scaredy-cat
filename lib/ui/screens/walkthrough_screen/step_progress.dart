import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/formatting/walkthrough/walkthrough_words.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_walkthrough_layout.dart';

/// One short capsule per walkthrough step, filled up to [step]. Screen
/// readers hear it as "Step 2 of 3".
class StepProgress extends StatelessWidget {
  const StepProgress(this.step, {super.key});

  final WalkthroughStep step;

  static final _round = BorderRadius.circular(AppRadius.capsule);

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: WalkthroughWords.position(step),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        for (final each in WalkthroughStep.values)
          _segment(AppLook.of(context), isFilled: each.index <= step.index),
      ],
    ),
  );

  static Widget _segment(AppLook look, {required bool isFilled}) =>
      SizedBox.fromSize(
        size: AppWalkthroughLayout.stepSegment,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isFilled
                ? look.colorScheme.secondary
                : look.surface.secondaryEdge,
            borderRadius: _round,
          ),
        ),
      );
}
