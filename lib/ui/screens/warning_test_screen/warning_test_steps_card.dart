import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/cards/app_card.dart';
import 'package:scaredy_cat/ui/theme/app_content_typography.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_warning_test_layout.dart';
import 'package:scaredy_cat/ui/theme/app_warning_test_typography.dart';

/// Start's card of numbered [steps]. The numbers are decoration: screen
/// readers hear each step's words in order.
class WarningTestStepsCard extends StatelessWidget {
  const WarningTestStepsCard(this.steps, {super.key});

  final List<String> steps;

  static const _padding = EdgeInsets.symmetric(
    horizontal: AppWarningTestLayout.stepsSide,
    vertical: AppWarningTestLayout.stepsVertical,
  );

  @override
  Widget build(BuildContext context) {
    final look = AppLook.of(context);
    return AppCard(
      child: Padding(
        padding: _padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppWarningTestLayout.stepGap,
          children: [
            for (final (index, step) in steps.indexed)
              _step(look, index + 1, step),
          ],
        ),
      ),
    );
  }

  static Widget _step(AppLook look, int number, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppWarningTestLayout.stepBadgeGap,
    children: [
      ExcludeSemantics(child: _badge(look, number)),
      Expanded(
        child: Text(
          text,
          style: AppContentTypography.statusMessage.copyWith(
            color: look.colorScheme.onSurface,
          ),
        ),
      ),
    ],
  );

  // The number scales down rather than spill out of its fixed badge.
  static Widget _badge(AppLook look, int number) => SizedBox.square(
    dimension: AppWarningTestLayout.stepBadge,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: look.surface.stepBadge,
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$number',
            style: AppWarningTestTypography.stepNumber.copyWith(
              color: look.colorScheme.secondary,
            ),
          ),
        ),
      ),
    ),
  );
}
