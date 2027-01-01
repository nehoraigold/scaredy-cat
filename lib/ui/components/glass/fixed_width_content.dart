import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_ui/material_ui.dart';

/// Lays [child] out [width] wide from the start edge, however narrow the
/// glass around it is, so the glass clips its content rather than squeeze it.
/// With no [width], the child is as wide as the glass.
class FixedWidthContent extends StatelessWidget {
  const FixedWidthContent({
    required this.width,
    required this.child,
    super.key,
  });

  final double? width;
  final Widget child;

  @override
  Widget build(BuildContext context) => OverflowBox(
    alignment: AlignmentDirectional.topStart,
    minWidth: width,
    maxWidth: width,
    fit: OverflowBoxFit.deferToChild,
    child: child,
  );
}
