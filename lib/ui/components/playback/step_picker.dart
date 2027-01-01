import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/domain/playback/skip_direction.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide.dart';
import 'package:scaredy_cat/ui/components/buttons/press_slide_detector.dart';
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
    required this.marked,
    required this.size,
    required this.onPress,
    required this.onPicked,
    required this.onClose,
    super.key,
  });

  final SkipDirection direction;
  final SkipAmount selected;

  /// The option under a pressing or sliding finger, drawn bigger and over the
  /// others.
  final SkipAmount? marked;
  final StepPickerSize size;

  /// Called when a finger touches an option. What it returns follows the
  /// finger; with null, the finger can only tap.
  final HoldStart onPress;

  /// Also called for [selected].
  final ValueChanged<SkipAmount> onPicked;

  /// Called when a screen reader dismisses the picker.
  final VoidCallback onClose;

  /// The option that a tap at [globalPosition] would pick, in the picker
  /// somewhere inside [area].
  static SkipAmount? amountAt(RenderBox area, Offset globalPosition) {
    final hits = BoxHitTestResult();
    area.hitTest(hits, position: area.globalToLocal(globalPosition));
    return hits.path
        .map((hit) => hit.target)
        .whereType<RenderMetaData>()
        .map((target) => target.metaData)
        .whereType<SkipAmount>()
        .firstOrNull;
  }

  @override
  State<StepPicker> createState() => _StepPickerState();
}

class _StepPickerState extends State<StepPicker> {
  // Behind the options rather than around them: it clips its child, and the
  // marked option reaches past its edge.
  static final _surface = RaisedSurface(
    gradient: AppGradients.sheet,
    depth: AppElevation.sheet,
    borderRadius: BorderRadius.circular(AppRadius.capsule),
    child: const SizedBox.expand(),
  );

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
    child: Stack(
      children: [
        Positioned.fill(child: _surface),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: PressSlideDetector(onPress: widget.onPress, child: _options()),
        ),
      ],
    ),
  );

  Widget _options() {
    final option = widget.size.option;
    return SizedBox(
      width: option,
      height: option * SkipAmount.values.length,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final amount in _paintOrder)
            Positioned(
              key: ValueKey(amount),
              bottom: option * amount.index,
              child: MetaData(metaData: amount, child: _option(amount)),
            ),
        ],
      ),
    );
  }

  /// The marked option last, so it's drawn over both neighbors.
  List<SkipAmount> get _paintOrder => [
    ...SkipAmount.values.where((amount) => amount != widget.marked),
    ?widget.marked,
  ];

  Widget _option(SkipAmount amount) => StepPickerOption(
    offset: widget.direction.offsetOf(amount),
    label: SkipAmountLabels.option(amount),
    isSelected: amount == widget.selected,
    isMarked: amount == widget.marked,
    size: widget.size,
    onTap: () => widget.onPicked(amount),
  );
}
