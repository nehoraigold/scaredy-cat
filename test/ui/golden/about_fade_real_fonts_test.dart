import 'package:flutter_test/flutter_test.dart';

import '../screens/about_fade_harness.dart';
import 'golden_surface.dart';

// Lives here for this folder's real fonts: at 2x the placeholder font makes
// the bar taller than a full fade, so the fade would never change.
void main() {
  testWidgets('#537 AC-5: at 2x text, at the end, the build info is clear of '
      'the fade', (tester) async {
    aboutPhone(tester, goldenSurface, textScale: 2);
    await openAboutWithBar(tester);
    await scrollAboutToEnd(tester);

    expect(tester.takeException(), isNull);
    expectBuildInfoAboveBar(tester);
  });

  testWidgets('#537 AC-7: while content is still below the screen, the fade '
      'covers it', (tester) async {
    aboutPhone(tester, goldenSurface, textScale: 2);
    await openAboutWithBar(tester);

    expectAboutScrolls(tester);
    expect(aboutPosition(tester).pixels, 0);
    expect(aboutFadeRect(tester).height, expectedAboutFade(tester));
    expect(aboutFadeRect(tester).height, greaterThan(aboutBarArea(tester)));
  });

  testWidgets('#537 E-1: flung to the top and back before it settles, the '
      'fade is the bar area again', (tester) async {
    aboutPhone(tester, goldenSurface, textScale: 2);
    await openAboutWithBar(tester);
    await scrollAboutToEnd(tester);

    await flingAbout(tester, 300);
    await tester.pump(const Duration(milliseconds: 50));
    expect(aboutPosition(tester).isScrollingNotifier.value, isTrue);
    expect(aboutFadeRect(tester).height, greaterThan(aboutBarArea(tester)));
    await scrollAboutToEnd(tester);

    expect(tester.takeException(), isNull);
    expectBuildInfoAboveBar(tester);
  });
}
