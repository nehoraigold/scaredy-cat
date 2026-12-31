import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';

/// The 1 dp line between a card's rows or cells. Between rows
/// ([Axis.vertical] cards) it starts [indent] in from the start edge and runs
/// to the end edge. Between cells ([Axis.horizontal]) it runs the full height.
class CardHairline extends StatelessWidget {
  const CardHairline({this.indent = 0, this.axis = Axis.vertical, super.key});

  final double indent;
  final Axis axis;

  @override
  Widget build(BuildContext context) => switch (axis) {
    Axis.vertical => Padding(
      padding: EdgeInsetsDirectional.only(start: indent),
      child: const SizedBox(height: AppSizes.hairline, child: _line),
    ),
    Axis.horizontal => const SizedBox(width: AppSizes.hairline, child: _line),
  };

  static const Widget _line = ColoredBox(color: AppSurfaceColors.hairline);
}
