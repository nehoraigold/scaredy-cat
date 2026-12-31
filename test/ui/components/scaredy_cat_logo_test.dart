import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../../fakes/fake_asset_bundle.dart';
import 'component_harness.dart';

const _logo = ScaredyCatLogo(LogoExpression.normal, size: AppSizes.logoHero);
const _logoBox = Size(AppSizes.logoHero, AppSizes.logoHero);

void main() {
  test('#159 AC-8, #169 AC-4, #261 AC-4: five expressions, each a no-fur '
      'asset', () async {
    expect(LogoExpression.values, hasLength(5));
    expect(LogoExpression.happy.assetPath, 'assets/logo/scaredycat_happy.svg');
    for (final expression in LogoExpression.values) {
      expect(
        expression.assetPath,
        'assets/logo/scaredycat_${expression.name}.svg',
      );
      expect(expression.assetPath, isNot(contains('_fur_chin')));
      final svg = await rootBundle.loadString(expression.assetPath);
      expect(svg, contains('<svg'));
    }
  });

  test('#169 AC-1, #204 AC-20: the logo sizes are 56 and 152', () {
    expect(AppSizes.logoMark, 56);
    expect(AppSizes.logoHero, 152);
  });

  testWidgets('#159 AC-12: the box is size by size before the SVG loads', (
    tester,
  ) async {
    await pumpComponent(tester, _logo);

    expect(tester.getSize(find.byType(ScaredyCatLogo)), _logoBox);
  });

  testWidgets('#261 E-4: the happy cat builds in a 48 by 48 box', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      const ScaredyCatLogo(LogoExpression.happy, size: 48),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ScaredyCatLogo)), const Size(48, 48));
  });

  testWidgets('#159 AC-11: the logo adds no semantics node', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, _logo);

    expect(
      find.descendant(
        of: find.byType(ScaredyCatLogo),
        matching: find.byWidgetPredicate(
          (widget) => widget is ExcludeSemantics && widget.excluding,
        ),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
    semantics.dispose();
  });

  testWidgets('#159 E-3: an unreadable SVG leaves an empty box, no error', (
    tester,
  ) async {
    final garbage = FakeAssetBundle({
      LogoExpression.normal.assetPath: utf8.encode('not an svg'),
    });
    await pumpComponent(
      tester,
      DefaultAssetBundle(bundle: garbage, child: _logo),
    );
    await tester.runAsync(() => Future<void>.delayed(Durations.long2));
    await tester.pump();

    expect(garbage.loadedKeys, contains(LogoExpression.normal.assetPath));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(ScaredyCatLogo)), _logoBox);
  });
}
