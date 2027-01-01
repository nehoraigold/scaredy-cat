import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/build_info/build_info.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';
import 'package:scaredy_cat/ui/theme/app_spacing.dart';

import '../app_harness.dart';
import '../fake_system_insets.dart';
import '../navigation/now_playing_harness.dart';
import 'about_screen_harness.dart';
import 'bottom_fade_harness.dart';

/// The bottom inset of an [aboutPhone], so its bar area is never 0.
const aboutHomeIndicator = 34.0;

final _aboutScreen = find.byType(AboutScreen);
final _aboutScrollable = inAbout(find.byType(Scrollable));

/// A phone of [size] with a home indicator.
void aboutPhone(WidgetTester tester, Size size, {double textScale = 1}) {
  usePhone(tester, size, textScale: textScale);
  fakeSystemInsets(tester, homeIndicator: aboutHomeIndicator);
}

/// Opens About while [nowPlayingMovie] plays, so the now-playing bar shows.
Future<AppHarness> openAboutWithBar(
  WidgetTester tester, {
  BuildInfo? info,
}) async {
  final app = await playThenLeave(tester, buildInfo: info ?? mockupBuildInfo);
  await openAboutFromSettings(tester);
  return app;
}

ScrollPosition aboutPosition(WidgetTester tester) =>
    tester.state<ScrollableState>(_aboutScrollable).position;

void expectAboutFits(WidgetTester tester) =>
    expect(aboutPosition(tester).maxScrollExtent, 0);

void expectAboutScrolls(WidgetTester tester) =>
    expect(aboutPosition(tester).maxScrollExtent, greaterThan(0));

/// Flings About by [distance] from near its top, because at large text the
/// bar can cover the middle. Doesn't wait for it to settle.
Future<void> flingAbout(WidgetTester tester, double distance) =>
    tester.flingFrom(
      tester.getTopLeft(_aboutScrollable) + const Offset(60, 60),
      Offset(0, distance),
      3000,
    );

/// Scrolls About, which must scroll, to its end.
Future<void> scrollAboutToEnd(WidgetTester tester) async {
  expectAboutScrolls(tester);
  await flingAbout(tester, -3000);
  await tester.pumpAndSettle();
  final position = aboutPosition(tester);
  expect(position.pixels, position.maxScrollExtent);
}

Rect aboutFadeRect(WidgetTester tester) => fadeRectIn(tester, _aboutScreen);

double aboutBarArea(WidgetTester tester) => barAreaIn(tester, _aboutScreen);

/// The fade height the rule gives for the current scroll offset: the bar
/// area grown by the content below, up to full height.
double expectedAboutFade(WidgetTester tester) {
  final barArea = aboutBarArea(tester);
  final grown = barArea + aboutPosition(tester).extentAfter;
  return math.max(barArea, math.min(grown, AppSizes.bottomFadeHeight));
}

/// With no bar, the fade is only the bottom inset, and the build info is
/// wholly on screen above it.
void expectBuildInfoAboveInset(WidgetTester tester) {
  final fade = aboutFadeRect(tester);
  final buildInfo = tester.getRect(aboutBuildInfo(mockupBuildInfo));
  expect(inAbout(nowPlayingBar), findsNothing);
  expect(aboutBarArea(tester), aboutHomeIndicator);
  expect(fade.height, aboutHomeIndicator);
  expect(buildInfo.top, greaterThanOrEqualTo(0));
  expect(buildInfo.bottom, lessThanOrEqualTo(fade.top));
}

/// With the bar, the fade is only the bar area, and the build info ends the
/// screen edge gap above it.
void expectBuildInfoAboveBar(WidgetTester tester, {BuildInfo? info}) {
  final fade = aboutFadeRect(tester);
  final buildInfo = tester.getRect(aboutBuildInfo(info ?? mockupBuildInfo));
  final bar = tester.getRect(inAbout(nowPlayingBar));
  expect(aboutBarArea(tester), greaterThan(aboutHomeIndicator));
  expect(fade.height, aboutBarArea(tester));
  expect(fade.top - buildInfo.bottom, moreOrLessEquals(AppSpacing.screenEdge));
  expect(buildInfo.bottom, lessThanOrEqualTo(bar.top));
}
