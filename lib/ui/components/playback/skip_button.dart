import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide_detector.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/playback/skip_arrow.dart';
import 'package:scaredy_cat/ui/components/playback/skip_hint_dots.dart';
import 'package:scaredy_cat/ui/formatting/playback/skip_amount_labels.dart';
import 'package:scaredy_cat/ui/formatting/playback/time_move_labels.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_timer_layout.dart';

/// Moves the timer by [offset]: a [SkipArrow] with no surface behind it. Its
/// number, its direction and what screen readers say ("Back 5 seconds") all
/// come from [offset]. The dots under it show that it can be held.
class SkipButton extends StatelessWidget {
  const SkipButton({
    required this.offset,
    required this.onPressed,
    required this.onHold,
    super.key,
  });

  static final _round = BorderRadius.circular(AppRadius.capsule);

  final Duration offset;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;

  /// Called on a long press, also while the button is disabled. What it
  /// returns follows the finger, or is cancelled at once for a screen reader's
  /// long press, which has none.
  final HoldStart onHold;

  // The hold is also a custom action, because iOS ignores the hint.
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: TimeMoveLabels.by(offset),
    onTap: onPressed,
    onLongPress: _holdWithoutFinger,
    onLongPressHint: SkipAmountLabels.change,
    customSemanticsActions: {
      const CustomSemanticsAction(label: SkipAmountLabels.change):
          _holdWithoutFinger,
    },
    excludeSemantics: true,
    child: HoldSlideDetector(
      onHold: onHold,
      child: SilentTapTarget(
        onTap: onPressed,
        borderRadius: _round,
        excludeFromSemantics: true,
        builder: _target,
      ),
    ),
  );

  void _holdWithoutFinger() => onHold()?.cancel();

  Widget _target(BuildContext context, bool isPressed) => PressedFill(
    isPressed: isPressed,
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    shape: BoxShape.circle,
    child: SizedBox.square(
      dimension: AppTimerLayout.skipButton,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SkipArrow(offset, color: _arrowColor(context)),
          const Positioned(bottom: AppSpacing.xs, child: SkipHintDots()),
        ],
      ),
    ),
  );

  Color _arrowColor(BuildContext context) => onPressed == null
      ? AppLook.of(context).timer.skipDisabled
      : Theme.of(context).colorScheme.onSurface;
}
