import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/domain/playback/skip_direction.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide.dart';
import 'package:scaredy_cat/ui/components/motion/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker_size.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/beside_playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/skip_amount_of.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Fades the `StepPicker` for [direction] in over its arrow, and out when
/// [direction] turns null. A leaving picker keeps its last look.
class StepPickerSwitcher extends StatelessWidget {
  const StepPickerSwitcher({
    required this.direction,
    required this.marked,
    required this.size,
    required this.onPress,
    required this.onPicked,
    required this.onClose,
    super.key,
  });

  /// The arrow whose picker is open.
  final SkipDirection? direction;
  final SkipAmount? marked;
  final StepPickerSize size;

  /// Called when a finger touches an option. What it returns follows the
  /// finger.
  final HoldSlide? Function(SkipDirection) onPress;
  final void Function(SkipDirection, SkipAmount) onPicked;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final direction = this.direction;
    return AnimatedSwitcher(
      duration: AppMotion.duration(context, AppMotion.quick),
      transitionBuilder: FadeRiseTransition.builder,
      child: direction == null
          ? const SizedBox.shrink()
          : _pickerRow(context, direction),
    );
  }

  Widget _pickerRow(BuildContext context, SkipDirection direction) =>
      BesidePlaybackControl.over(
        direction,
        key: ValueKey(direction),
        child: StepPicker(
          direction: direction,
          selected: watchSkipAmount(context, direction).amount,
          marked: marked,
          size: size,
          onPress: () => onPress(direction),
          onPicked: (amount) => onPicked(direction, amount),
          onClose: onClose,
        ),
      );
}
