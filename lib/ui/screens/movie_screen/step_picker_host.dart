import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/domain/playback/skip_direction.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide.dart';
import 'package:scaredy_cat/ui/components/motion/fade_rise_transition.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker_size.dart';
import 'package:scaredy_cat/ui/components/screen_parts/outside_use_region.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/beside_playback_control.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/choose_skip_and_announce.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/skip_amount_of.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/step_picker_slide.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_header.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// Floats the `StepPicker` of a held skip arrow over the timer, so nothing on
/// it moves. It isn't an `Overlay`, so the picker slides away with the screen.
class StepPickerHost extends StatefulWidget {
  const StepPickerHost({
    required this.canOpen,
    required this.aboveArrows,
    required this.builder,
    super.key,
  });

  /// Turning false closes an open picker.
  final bool canOpen;

  /// From this widget's edges to the row the picker stands in.
  final EdgeInsets aboveArrows;

  /// Builds the timer, which calls `open` for the arrow that is held. What
  /// that returns follows the finger.
  final Widget Function(HoldSlide? Function(SkipDirection) open) builder;

  @override
  State<StepPickerHost> createState() => _StepPickerHostState();
}

class _StepPickerHostState extends State<StepPickerHost> {
  /// The arrow whose picker is open.
  SkipDirection? _direction;

  /// The finger that opened it.
  StepPickerSlide? _slide;

  // Not the picker's own: a leaving and an entering one can exist together.
  final _pickerArea = GlobalKey();

  @override
  void didUpdateWidget(StepPickerHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.canOpen) _forgetPicker();
  }

  // The haptic is here, not at the arrow, so that a hold that opens nothing,
  // such as a second finger's, gives none.
  HoldSlide? _open(SkipDirection direction) {
    if (!widget.canOpen || _direction != null) return null;
    context.read<TapFeedback>().confirmTap();
    final slide = StepPickerSlide(
      amountAt: _amountAt,
      onMarked: () => setState(() {}),
      onPicked: (amount) => _pick(direction, amount),
    );
    setState(() {
      _direction = direction;
      _slide = slide;
    });
    return slide;
  }

  SkipAmount? _amountAt(Offset globalPosition) => StepPicker.amountAt(
    _pickerArea.currentContext!.findRenderObject()! as RenderBox,
    globalPosition,
  );

  void _close() => setState(_forgetPicker);

  void _forgetPicker() {
    _slide?.end();
    _slide = null;
    _direction = null;
  }

  // A second tap in the same frame reaches a picker that has closed.
  void _pick(SkipDirection direction, SkipAmount amount) {
    if (_direction == null) return;
    _close();
    chooseSkipAndAnnounce(context, direction, amount);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _direction == null,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _close();
    },
    child: LayoutBuilder(
      builder: (context, constraints) =>
          _stacked(StepPickerSize.forHeight(constraints.maxHeight)),
    ),
  );

  Widget _stacked(StepPickerSize size) => Stack(
    fit: StackFit.passthrough,
    children: [
      widget.builder(_open),
      Positioned(
        left: widget.aboveArrows.left,
        right: widget.aboveArrows.right,
        bottom: widget.aboveArrows.bottom,
        // Outside the switcher, which keeps a leaving picker as it was: a
        // region inside it would still take the taps around it.
        child: OutsideUseRegion(
          key: _pickerArea,
          isOpen: _direction != null,
          groupId: TimerHeader.tapGroup,
          onOutsideUse: _close,
          child: _switcher(size),
        ),
      ),
    ],
  );

  Widget _switcher(StepPickerSize size) {
    final direction = _direction;
    return AnimatedSwitcher(
      duration: AppMotion.duration(context, AppMotion.quick),
      transitionBuilder: FadeRiseTransition.builder,
      child: direction == null
          ? const SizedBox.shrink()
          : _pickerRow(direction, size),
    );
  }

  Widget _pickerRow(SkipDirection direction, StepPickerSize size) =>
      BesidePlaybackControl.over(
        direction,
        key: ValueKey(direction),
        child: StepPicker(
          direction: direction,
          selected: watchSkipAmount(context, direction).amount,
          marked: _slide?.marked,
          size: size,
          onPicked: (amount) => _pick(direction, amount),
          onClose: _close,
        ),
      );
}
