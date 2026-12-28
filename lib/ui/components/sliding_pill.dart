import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

/// The selection pill behind a row of equal cells: it fills one of [count]
/// cells and moves to the cell at [selectedIndex], retargeting from wherever
/// it is.
///
/// Each move slides or cuts by the reduce-motion value in force before the
/// selection changed, and keeps that until the next change. So a choice that
/// itself changes reduce motion moves the pill under the setting being left,
/// and a slide that has started is never cut short.
class SlidingPill extends StatefulWidget {
  const SlidingPill({
    required this.selectedIndex,
    required this.count,
    required this.decoration,
    super.key,
  });

  final int selectedIndex;
  final int count;
  final BoxDecoration decoration;

  @override
  State<SlidingPill> createState() => _SlidingPillState();
}

class _SlidingPillState extends State<SlidingPill> {
  // A new pill starts at its cell, so its first duration is never used.
  Duration _slide = Duration.zero;
  bool _wasReduced = false;

  // Flutter runs didUpdateWidget before the didChangeDependencies of the
  // same frame, so when one choice changes both the selection and reduce
  // motion, _slide still sees the value from before.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _wasReduced = AppMotion.isReduced(context);
  }

  @override
  void didUpdateWidget(SlidingPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex == oldWidget.selectedIndex) return;
    _slide = _wasReduced ? Duration.zero : AppMotion.move;
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: widget.selectedIndex.toDouble()),
    duration: _slide,
    curve: AppMotion.standard,
    builder: (_, cell, pill) => CustomSingleChildLayout(
      delegate: _CellLayout(
        cell: cell,
        count: widget.count,
        textDirection: Directionality.of(context),
      ),
      child: pill,
    ),
    // Clipped to its box as Material clips Ink, so its antialiased edges
    // match the pill each tab used to paint for itself.
    child: ClipRect(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(decoration: widget.decoration),
    ),
  );
}

// Sizes and places the pill with the same arithmetic as a Row of equal
// Expanded cells, so at rest it covers its cell to the last bit.
class _CellLayout extends SingleChildLayoutDelegate {
  const _CellLayout({
    required this.cell,
    required this.count,
    required this.textDirection,
  });

  final double cell;
  final int count;
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(
        Size(constraints.maxWidth / count, constraints.maxHeight),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final start = childSize.width * cell;
    return Offset(switch (textDirection) {
      TextDirection.ltr => start,
      TextDirection.rtl => size.width - start - childSize.width,
    }, 0);
  }

  @override
  bool shouldRelayout(_CellLayout oldDelegate) =>
      cell != oldDelegate.cell ||
      count != oldDelegate.count ||
      textDirection != oldDelegate.textDirection;
}
