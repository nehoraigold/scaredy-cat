import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_toggle.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'component_harness.dart';
import 'now_playing_bar_harness.dart';

Future<void> _pumpToggle(WidgetTester tester, {required bool isPlaying}) =>
    pumpComponent(
      tester,
      Center(
        child: NowPlayingToggle(
          progress: 0.5,
          isPlaying: isPlaying,
          onPressed: () {},
        ),
      ),
    );

void main() {
  testWidgets('E-7: with reduce motion the glyph swaps in one frame', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pumpToggle(tester, isPlaying: true);

    await _pumpToggle(tester, isPlaying: false);

    expect(toggleGlyph(AppGlyph.pause), findsNothing);
    expect(toggleGlyph(AppGlyph.play), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('E-7: without it the glyph fades over AppMotion.fade', (
    tester,
  ) async {
    await _pumpToggle(tester, isPlaying: true);

    await _pumpToggle(tester, isPlaying: false);
    await tester.pump(AppMotion.fade ~/ 2);
    expect(toggleGlyph(AppGlyph.pause), findsOneWidget);
    expect(toggleGlyph(AppGlyph.play), findsOneWidget);

    await tester.pumpAndSettle();
    expect(toggleGlyph(AppGlyph.pause), findsNothing);
    expect(toggleGlyph(AppGlyph.play), findsOneWidget);
  });
}
