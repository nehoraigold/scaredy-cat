import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/domain/playback/skip_direction.dart';
import 'package:scaredy_cat/ui/components/cards/raised_surface.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker_option.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker_size.dart';
import 'package:scaredy_cat/ui/formatting/playback/skip_amount_labels.dart';
import 'package:scaredy_cat/ui/theme/app_elevation.dart';
import 'package:scaredy_cat/ui/theme/app_gradients.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

/// How far the skip arrow for [direction] moves: every [SkipAmount] in a
/// raised capsule, the smallest at the bottom, nearest the thumb. Screen
/// readers hear one radio group and move to it when it opens.
class StepPicker extends StatefulWidget {
  const StepPicker({
    required this.direction,
    required this.selected,
    required this.size,
    required this.onPicked,
    required this.onClose,
    super.key,
  });

  final SkipDirection direction;
  final SkipAmount selected;
  final StepPickerSize size;

  /// Never called for [selected].
  final ValueChanged<SkipAmount> onPicked;

  /// Called for [selected], and when a screen reader dismisses the picker.
  final VoidCallback onClose;

  @override
  State<StepPicker> createState() => _StepPickerState();
}

class _StepPickerState extends State<StepPicker> {
  static final _capsule = BorderRadius.circular(AppRadius.capsule);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _takeFocus());
  }

  // Only once the first frame has given the picker its semantics node.
  void _takeFocus() {
    if (!mounted) return;
    context.findRenderObject()?.sendSemanticsEvent(const FocusSemanticEvent());
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    role: SemanticsRole.radioGroup,
    label: SkipAmountLabels.choice(widget.direction),
    onDismiss: widget.onClose,
    child: RaisedSurface(
      gradient: AppGradients.sheet,
      depth: AppElevation.sheet,
      borderRadius: _capsule,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final amount in SkipAmount.values.reversed) _option(amount),
          ],
        ),
      ),
    ),
  );

  Widget _option(SkipAmount amount) {
    final isSelected = amount == widget.selected;
    return StepPickerOption(
      offset: widget.direction.offsetOf(amount),
      label: SkipAmountLabels.option(amount),
      isSelected: isSelected,
      size: widget.size,
      onTap: isSelected ? widget.onClose : () => widget.onPicked(amount),
    );
  }
}
