import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import 'golden_frame.dart';
import 'golden_test_case.dart';

const _surfaceSize = Size(200, 200);

/// The no-fur cat's face is see-through, so it only ever sits on the
/// background (why: #169).
Widget _logoOnBackground(LogoExpression expression) => Builder(
  builder: (context) => ColoredBox(
    color: Theme.of(context).colorScheme.surface,
    child: Center(child: ScaredyCatLogo(expression, size: AppSizes.logoHero)),
  ),
);

void main() {
  for (final expression in LogoExpression.values) {
    testGolden(
      '#169 AC-8: the ${expression.name} cat on background',
      goldenFile: 'goldens/logo/${expression.name}_on_background.png',
      surface: _surfaceSize,
      pumpState: (tester) async {
        await tester.pumpWidget(GoldenFrame(_logoOnBackground(expression)));
        await tester.pump();
      },
    );
  }
}
