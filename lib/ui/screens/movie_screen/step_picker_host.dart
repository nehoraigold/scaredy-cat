import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/domain/haptics/tap_feedback.dart';
import 'package:scaredy_cat/domain/playback/skip_amount.dart';
import 'package:scaredy_cat/domain/playback/skip_direction.dart';
import 'package:scaredy_cat/ui/components/buttons/hold_slide.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker.dart';
import 'package:scaredy_cat/ui/components/playback/step_picker_size.dart';
import 'package:scaredy_cat/ui/components/screen_parts/outside_use_region.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/choose_skip_and_announce.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/step_picker_slide.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/step_picker_switcher.dart';
import 'package:scaredy_cat/ui/screens/movie_screen/timer_header.dart';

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

  /// The finger that marks and picks: the one that opened the picker until it
  /// lifts, then the first to press an option.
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
    setState(() => _direction = direction);
    return _follow(direction);
  }

  // Null leaves the finger a plain tap, so only one at a time can mark.
  HoldSlide? _press(SkipDirection direction) {
    final isFollowing = _slide?.hasEnded == false;
    if (_direction != direction || isFollowing) return null;
    return _follow(direction);
  }

  HoldSlide _follow(SkipDirection direction) => _slide = StepPickerSlide(
    amountAt: _amountAt,
    onMarked: () => setState(() {}),
    onPicked: (amount) => _pick(direction, amount),
  );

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
          child: StepPickerSwitcher(
            direction: _direction,
            marked: _slide?.marked,
            size: size,
            onPress: _press,
            onPicked: _pick,
            onClose: _close,
          ),
        ),
      ),
    ],
  );
}
