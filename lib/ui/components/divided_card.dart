import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/app_card.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// One [AppCard] holding a list: its [children] stacked along [axis], with a
/// hairline between each pair. The line adds to the card's size and is never
/// taken from a child's, as the mockups' CSS borders do.
///
/// Along [Axis.vertical], each line starts [dividerIndent] in from the start
/// edge and runs to the end edge. Along [Axis.horizontal], the children share
/// the width equally and each line runs the full height.
class DividedCard extends StatelessWidget {
  const DividedCard({
    required this.children,
    this.axis = Axis.vertical,
    this.dividerIndent = 0,
    super.key,
  });

  final List<Widget> children;
  final Axis axis;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) =>
      AppCard(child: axis == Axis.vertical ? _column() : _row());

  Widget _column() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: _divided(
      (child) => child,
      Padding(
        padding: EdgeInsetsDirectional.only(start: dividerIndent),
        child: const SizedBox(height: AppSizes.hairline, child: _hairline),
      ),
    ),
  );

  Widget _row() => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _divided(
        (child) => Expanded(child: child),
        const SizedBox(width: AppSizes.hairline, child: _hairline),
      ),
    ),
  );

  List<Widget> _divided(Widget Function(Widget) cell, Widget line) => [
    for (final (index, child) in children.indexed) ...[
      if (index > 0) line,
      cell(child),
    ],
  ];

  static const Widget _hairline = ColoredBox(color: AppSurfaceColors.hairline);
}
