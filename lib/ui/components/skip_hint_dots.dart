import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// The three dots that mark a skip arrow as holdable. Decoration only.
class SkipHintDots extends StatelessWidget {
  const SkipHintDots({super.key});

  static const _count = 3;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: AppSpacing.xs,
    children: List.filled(_count, _dot(context)),
  );

  Widget _dot(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      shape: BoxShape.circle,
    ),
    child: const SizedBox.square(dimension: AppTimerLayout.skipHintDot),
  );
}
