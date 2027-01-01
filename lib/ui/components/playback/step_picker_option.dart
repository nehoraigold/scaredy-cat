import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/buttons/pressed_fill.dart';
import 'package:scaredy_cat/ui/components/buttons/silent_tap_target.dart';
import 'package:scaredy_cat/ui/components/playback/skip_arrow.dart';
import 'package:scaredy_cat/ui/components/playback/step_option_marker.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker_size.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

/// One option of a `StepPicker`: a round [SkipArrow] for [offset], on a
/// violet circle when selected. Screen readers hear it as one radio button.
class StepPickerOption extends StatelessWidget {
  const StepPickerOption({
    required this.offset,
    required this.label,
    required this.isSelected,
    required this.size,
    required this.onTap,
    this.isMarked = false,
    super.key,
  });

  final Duration offset;
  final String label;
  final bool isSelected;
  final StepPickerSize size;
  final VoidCallback onTap;

  /// Whether a pressing or sliding finger is over it. Only drawn, never
  /// announced.
  final bool isMarked;

  static final _round = BorderRadius.circular(AppRadius.capsule);

  // The marker is inside the target, so the target doesn't grow.
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    inMutuallyExclusiveGroup: true,
    checked: isSelected,
    button: true,
    label: label,
    onTap: onTap,
    excludeSemantics: true,
    child: SilentTapTarget(
      onTap: onTap,
      borderRadius: _round,
      builder: (context, isPressed) => StepOptionMarker(
        isMarked: isMarked,
        child: _circle(context, isFilled: isPressed || isMarked),
      ),
    ),
  );

  Widget _circle(BuildContext context, {required bool isFilled}) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isSelected ? colors.primary : null,
        shape: BoxShape.circle,
      ),
      child: PressedFill(
        isPressed: isFilled,
        color: AppLook.of(context).surface.rowPressed,
        shape: BoxShape.circle,
        child: SizedBox.square(
          dimension: size.option,
          child: Center(
            child: SkipArrow.option(
              offset,
              glyph: size.glyph,
              color: isSelected ? colors.onPrimary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
