import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_glass_colors.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';

/// The selected tab's pill: it fills one of [count] equal cells and slides
/// to the cell at [selectedIndex], retargeting from wherever it is.
class SlidingTabPill extends StatelessWidget {
  const SlidingTabPill({
    required this.selectedIndex,
    required this.count,
    super.key,
  });

  static final _pill = BorderRadius.circular(AppRadius.tabPill);

  final int selectedIndex;
  final int count;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: selectedIndex.toDouble()),
    duration: AppMotion.duration(context, AppMotion.move),
    curve: AppMotion.standard,
    builder: (_, cell, pill) => CustomSingleChildLayout(
      delegate: _CellLayout(
        cell: cell,
        count: count,
        textDirection: Directionality.of(context),
      ),
      child: pill,
    ),
    // Clipped to its box as Material clips Ink, so its antialiased edges
    // match the pill each tab used to paint for itself.
    child: ClipRect(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppGlassColors.tabPill,
          borderRadius: _pill,
        ),
      ),
    ),
  );
}

// Sizes and places the pill with the same arithmetic as a Row of equal
// Expanded cells, so at rest it covers its tab to the last bit.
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
