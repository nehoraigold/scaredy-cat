import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_shell.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/navigation/tabs/app_destination.dart';
import 'package:scaredy_cat/ui/navigation/tabs/glass_tab_bar.dart';
import 'package:scaredy_cat/ui/navigation/tabs/swipeable_tab_pages.dart';
import 'package:scaredy_cat/ui/theme/app_look.dart';

import '../fake_system_insets.dart';

final _tabs = [
  for (final glyph in [AppGlyph.movies, AppGlyph.about])
    AppDestination(
      label: glyph.name,
      glyph: glyph,
      builder: (_) => const SizedBox.expand(),
    ),
];

final _fade = find.byWidgetPredicate(
  (widget) =>
      widget is DecoratedBox &&
      (widget.decoration as BoxDecoration?)?.gradient ==
          AppLook.standard.gradients.bottomFade,
);

/// Pumps the shell with [systemInset] at the bottom and returns how far the
/// tab bar's bottom edge sits above the screen's.
Future<double> _gapBelowBar(
  WidgetTester tester, {
  double systemInset = 0,
  double keyboard = 0,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  fakeSystemInsets(tester, homeIndicator: systemInset, keyboard: keyboard);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: AppShell(destinations: _tabs)));
  return 844 - tester.getBottomLeft(find.byType(GlassTabBar)).dy;
}

void main() {
  testWidgets('#200 AC-7: on iOS the bars sit 8 into the home indicator '
      'inset, 26 above a 34 inset', (tester) async {
    expect(await _gapBelowBar(tester, systemInset: 34), 26);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('#200 AC-7: on Android the bars stay clear of the whole '
      'system inset', (tester) async {
    expect(await _gapBelowBar(tester, systemInset: 24), 24);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('#200 AC-7: the bars never sit less than 12 above the edge', (
    tester,
  ) async {
    expect(await _gapBelowBar(tester), 12);
    expect(await _gapBelowBar(tester, systemInset: 16), 12);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('#200 AC-14: above the keyboard the bars keep an 8 dp gap', (
    tester,
  ) async {
    expect(await _gapBelowBar(tester, systemInset: 34, keyboard: 300), 308);
  }, variant: TargetPlatformVariant.all());

  testWidgets('AC-5: on iOS the bar gap is 26 mid-dismiss, 308 above an '
      'open keyboard and 26 with it closed', (tester) async {
    // Plain padding is 25 mid-dismiss, so a gap read from it would be 17.
    expect(await _gapBelowBar(tester, systemInset: 34, keyboard: 9), 26);
    expect(await _gapBelowBar(tester, systemInset: 34, keyboard: 300), 308);
    expect(await _gapBelowBar(tester, systemInset: 34), 26);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('#200: a dark fade, full width and 200 high, lies over the '
      'content at the bottom and ignores touches', (tester) async {
    await _gapBelowBar(tester, systemInset: 34);

    expect(tester.getRect(_fade), const Rect.fromLTRB(0, 644, 390, 844));
    expect(
      find.ancestor(of: _fade, matching: find.byType(IgnorePointer)),
      findsWidgets,
    );
    final stack = find.ancestor(of: _fade, matching: find.byType(Stack)).first;
    final layers = tester.widget<Stack>(stack).children;
    expect(layers.first, isA<SwipeableTabPages>(), reason: 'content under it');
  });

  test('#200: the fade runs from clear to 78% of the background', () {
    final fade = AppLook.standard.gradients.bottomFade as LinearGradient;
    expect(fade.begin, Alignment.topCenter);
    expect(fade.colors.first, const Color(0x0008060C));
    expect(fade.colors.last, const Color(0xC708060C));
  });
}
