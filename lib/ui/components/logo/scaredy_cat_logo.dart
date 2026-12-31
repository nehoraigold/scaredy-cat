import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';

/// The cat mark in one [expression], always decorative because the text next
/// to it already says everything.
///
/// The fixed width and height reserve the square while the SVG loads, or if
/// it fails to, so the layout never shifts.
class ScaredyCatLogo extends StatelessWidget {
  const ScaredyCatLogo(this.expression, {required this.size, super.key});

  final LogoExpression expression;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SvgPicture.asset(
      expression.assetPath,
      width: size,
      height: size,
      excludeFromSemantics: true,
    ),
  );
}
