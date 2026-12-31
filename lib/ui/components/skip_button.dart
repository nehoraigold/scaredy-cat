import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/skip_arrow.dart';
import 'package:scaredy_cat/ui/formatting/time_move_labels.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_timer_colors.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// Moves the timer by [offset]: a [SkipArrow] with no surface behind it. Its
/// number, its direction and what screen readers say ("Back 5 seconds") all
/// come from [offset].
class SkipButton extends StatelessWidget {
  const SkipButton({required this.offset, required this.onPressed, super.key});

  static final _round = BorderRadius.circular(AppRadius.capsule);

  final Duration offset;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: TimeMoveLabels.by(offset),
    onTap: onPressed,
    excludeSemantics: true,
    child: SilentTapTarget(
      onTap: onPressed,
      borderRadius: _round,
      excludeFromSemantics: true,
      builder: _target,
    ),
  );

  Widget _target(BuildContext context, bool isPressed) {
    final colors = Theme.of(context).colorScheme;
    final isEnabled = onPressed != null;
    return PressedFill(
      isPressed: isPressed,
      color: colors.surfaceContainerHighest,
      shape: BoxShape.circle,
      child: SizedBox.square(
        dimension: AppTimerLayout.skipButton,
        child: Center(
          child: SkipArrow(
            offset,
            color: isEnabled ? colors.onSurface : AppTimerColors.skipDisabled,
          ),
        ),
      ),
    );
  }
}
