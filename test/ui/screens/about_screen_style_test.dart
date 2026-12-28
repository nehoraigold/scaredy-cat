import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/tab_title.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/theme/app_about_typography.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';
import 'package:scaredy_cat/ui/theme/app_surface_colors.dart';
import 'package:scaredy_cat/ui/theme/app_typography.dart';

import 'about_screen_harness.dart';

const _statusBarHeight = 40.0;

ColorScheme _colors(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(AboutScreen))).colorScheme;

void main() {
  testWidgets('AC-2, #204: the heading is the tab title', (tester) async {
    await openAbout(tester);

    expect(
      inAbout(find.widgetWithText(TabTitle, AboutScreen.heading)),
      findsOne,
    );
    final heading = tester.widget<Text>(aboutHeading);
    expect(heading.style?.fontSize, AppTypography.tabTitle.fontSize);
    expect(heading.style?.fontFamily, AppTypography.tabTitle.fontFamily);
  });

  testWidgets('AC-3, #204: the body is 19 dp in the About body color', (
    tester,
  ) async {
    await openAbout(tester);

    final body = tester.widget<Text>(aboutBody);

    expect(
      body.style,
      AppAboutTypography.body.copyWith(color: AppSurfaceColors.aboutBody),
    );
  });

  testWidgets('AC-4: neither the heading nor the body uses the accent', (
    tester,
  ) async {
    await openAbout(tester);
    final colors = _colors(tester);

    final heading = tester.renderObject<RenderParagraph>(aboutHeading);
    final body = tester.renderObject<RenderParagraph>(aboutBody);
    expect(heading.text.style?.color, colors.onSurface);
    expect(body.text.style?.color, AppSurfaceColors.aboutBody);
    for (final text in [heading, body]) {
      expect(text.text.style?.color, isNot(colors.primary));
    }
  });

  testWidgets('AC-5: the heading is a header and the body is plain text', (
    tester,
  ) async {
    await openAbout(tester);

    expect(
      tester.getSemantics(aboutHeading),
      matchesSemantics(label: AboutScreen.heading, isHeader: true),
    );
    expect(
      tester.getSemantics(aboutBody),
      matchesSemantics(label: AboutScreen.body),
    );
  });

  testWidgets('AC-7: the heading stays below the status bar', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: _statusBarHeight);
    tester.view.viewPadding = const FakeViewPadding(top: _statusBarHeight);
    addTearDown(tester.view.reset);

    await openAbout(tester);

    expect(
      tester.getTopLeft(aboutHeading).dy,
      greaterThanOrEqualTo(_statusBarHeight + AppSpacing.headerTop),
    );
  });

  testWidgets('#204 AC-11: the build info is 14 dp, centered, muted and '
      'tabular', (tester) async {
    await openAbout(tester, info: mockupBuildInfo);

    final text = tester.widget<Text>(aboutBuildInfo(mockupBuildInfo));

    expect(text.textAlign, TextAlign.center);
    expect(
      text.style,
      AppAboutTypography.buildInfo.copyWith(
        color: _colors(tester).onSurfaceVariant,
      ),
    );
  });
}
