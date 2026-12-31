import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// The three dots that mark a skip arrow as holdable. Decoration only.
class SkipHintDots extends StatelessWidget {
  const SkipHintDots({super.key});

  @override
  Widget build(BuildContext context) {
    final dot = DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        shape: BoxShape.circle,
      ),
      child: const SizedBox.square(dimension: AppTimerLayout.skipHintDot),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [dot, dot, dot],
    );
  }
}
