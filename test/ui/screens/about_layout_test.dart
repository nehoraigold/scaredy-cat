import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/logo/logo_expression.dart';
import 'package:scaredy_cat/ui/components/logo/scaredy_cat_logo.dart';
import 'package:scaredy_cat/ui/components/screen_parts/screen_header.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../find_logo.dart';
import '../golden/mockup_phone.dart';
import 'about_screen_harness.dart';

final _cat = inAbout(findLogo(LogoExpression.happy, size: AppSizes.logoHero));

void _useViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets(
    '#204 AC-13, #248: the cat is the happy one, 152 dp, centered and '
    'decorative',
    (tester) async {
      final semantics = tester.ensureSemantics();
      _useViewport(tester, mockupPhone);
      await openAbout(tester);

      expect(_cat, findsOneWidget);
      expect(AppSizes.logoHero, 152);
      final cat = tester.getRect(_cat);
      expect(cat.size, const Size.square(152));
      expect(cat.center.dx, mockupPhone.width / 2);
      final logo = tester.widget<ScaredyCatLogo>(_cat);
      expect(logo.expression, LogoExpression.happy);
      expect(
        find.descendant(
          of: _cat,
          matching: find.byWidgetPredicate(
            (widget) => widget is ExcludeSemantics && widget.excluding,
          ),
        ),
        findsOneWidget,
      );
      semantics.dispose();
    },
  );

  testWidgets('#204 AC-14, #248 AC-4: header, body, cat, then build info, '
      'which is centered and on screen', (tester) async {
    _useViewport(tester, mockupPhone);
    await openAbout(tester, info: mockupBuildInfo);

    final header = tester.getRect(inAbout(find.byType(ScreenHeader)));
    final cat = tester.getRect(_cat);
    final body = tester.getRect(aboutBody);
    final buildInfo = tester.getRect(aboutBuildInfo(mockupBuildInfo));

    expect(body.top - header.bottom, AppSpacing.aboutBodyTop);
    expect(cat.top - body.bottom, AppSpacing.aboutBodyBottom);
    expect(buildInfo.top - cat.bottom, greaterThan(AppSpacing.xl));
    expect(buildInfo.center.dx, mockupPhone.width / 2);
    expect(buildInfo.bottom, lessThan(mockupPhone.height));
  });

  testWidgets('#204 AC-15: at 2x text on a small phone it scrolls to the '
      'build info with no overflow', (tester) async {
    _useViewport(tester, const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openAbout(tester, info: mockupBuildInfo);

    final scrollable = inAbout(find.byType(Scrollable));
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.fling(scrollable, const Offset(0, -3000), 3000);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(position.pixels, position.maxScrollExtent);
    final buildInfo = tester.getRect(aboutBuildInfo(mockupBuildInfo));
    expect(
      buildInfo.bottom,
      lessThanOrEqualTo(tester.getRect(scrollable).bottom),
    );
  });

  testWidgets('#204 AC-16: when it fits, the build info is pinned the same '
      'distance from the bottom on any phone height', (tester) async {
    _useViewport(tester, mockupPhone);
    await openAbout(tester, info: mockupBuildInfo);
    final gaps = <double>[];
    for (final height in [844.0, 1000.0]) {
      tester.view.physicalSize = Size(mockupPhone.width, height);
      await tester.pumpAndSettle();
      final buildInfo = tester.getRect(aboutBuildInfo(mockupBuildInfo));
      gaps.add(height - buildInfo.bottom);
    }

    final bars = MediaQuery.paddingOf(tester.element(aboutBody)).bottom;
    expect(gaps.first, gaps.last);
    expect(gaps.first, AppSpacing.screenEdge + bars);
  });
}
