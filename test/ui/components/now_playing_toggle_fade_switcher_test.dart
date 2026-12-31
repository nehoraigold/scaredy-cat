import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/glyphs/app_glyph.dart';
import 'package:scaredy_cat/ui/components/motion/fade_switcher.dart';
import 'package:scaredy_cat/ui/components/playback/now_playing_toggle.dart';
import 'package:scaredy_cat/ui/components/playback/playback_control.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import 'component_harness.dart';
import 'now_playing_bar_harness.dart';

Future<void> _pumpToggle(
  WidgetTester tester, {
  required bool isPlaying,
  double progress = 0.5,
  VoidCallback? onPressed,
}) => pumpComponent(
  tester,
  Center(
    child: NowPlayingToggle(
      progress: progress,
      isPlaying: isPlaying,
      onPressed: onPressed ?? () {},
    ),
  ),
);

Finder _inToggle(Type type) => find.descendant(
  of: find.byType(NowPlayingToggle),
  matching: find.byType(type),
);

void _expectOnly(AppGlyph shown, AppGlyph hidden) {
  expect(toggleGlyph(shown), findsOneWidget);
  expect(toggleGlyph(hidden), findsNothing);
}

void _reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  testWidgets('AC-1: the glyph sits in the one FadeSwitcher', (tester) async {
    await _pumpToggle(tester, isPlaying: true);

    expect(_inToggle(FadeSwitcher), findsOneWidget);
    expect(_inToggle(AnimatedSwitcher), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(FadeSwitcher),
        matching: find.byType(AnimatedSwitcher),
      ),
      findsOneWidget,
    );
  });

  testWidgets('AC-2: pause to play cross-fades over AppMotion.fade', (
    tester,
  ) async {
    await _pumpToggle(tester, isPlaying: true);

    await _pumpToggle(tester, isPlaying: false);
    await tester.pump(AppMotion.fade ~/ 2);
    expect(toggleGlyph(AppGlyph.pause), findsOneWidget);
    expect(toggleGlyph(AppGlyph.play), findsOneWidget);

    await tester.pumpAndSettle();
    _expectOnly(AppGlyph.play, AppGlyph.pause);
  });

  testWidgets('AC-3: with reduce motion play to pause is a cut', (
    tester,
  ) async {
    _reduceMotion(tester);
    await _pumpToggle(tester, isPlaying: false);

    await _pumpToggle(tester, isPlaying: true);

    _expectOnly(AppGlyph.pause, AppGlyph.play);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-5: rapid flips end on the final glyph', (tester) async {
    await _pumpToggle(tester, isPlaying: false);

    for (final isPlaying in [true, false]) {
      await _pumpToggle(tester, isPlaying: isPlaying);
      await tester.pump(AppMotion.fade ~/ 4);
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    _expectOnly(AppGlyph.play, AppGlyph.pause);
  });

  testWidgets('AC-6: a new progress with the same glyph runs no animation', (
    tester,
  ) async {
    await _pumpToggle(tester, isPlaying: false);

    await _pumpToggle(tester, isPlaying: false, progress: 0.8);

    expect(tester.hasRunningAnimations, isFalse);
    _expectOnly(AppGlyph.play, AppGlyph.pause);
  });

  testWidgets('AC-7: the first build shows play with no animation', (
    tester,
  ) async {
    await _pumpToggle(tester, isPlaying: false);

    _expectOnly(AppGlyph.play, AppGlyph.pause);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('AC-8: mid-fade the button keeps one labeled node', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpToggle(tester, isPlaying: true);

    await _pumpToggle(tester, isPlaying: false);
    await tester.pump(AppMotion.fade ~/ 2);

    final button = find.bySemanticsLabel(NowPlayingToggle.resumeLabel);
    expect(button, findsOneWidget);
    expect(find.bySemanticsLabel(PlaybackControl.pauseLabel), findsNothing);
    expect(tester.getSemantics(button).hasChildren, isFalse);
    semantics.dispose();
  });

  for (final progress in [0.0, 1.0]) {
    testWidgets('AC-9: swapping the glyph at progress $progress throws '
        'nothing', (tester) async {
      await _pumpToggle(tester, isPlaying: true, progress: progress);

      await _pumpToggle(tester, isPlaying: false, progress: progress);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      _expectOnly(AppGlyph.play, AppGlyph.pause);
    });
  }

  testWidgets('AC-10: a tap mid-fade calls onPressed once', (tester) async {
    var presses = 0;
    await _pumpToggle(tester, isPlaying: true, onPressed: () => presses++);
    await _pumpToggle(tester, isPlaying: false, onPressed: () => presses++);
    await tester.pump(AppMotion.fade ~/ 2);

    await tester.tap(find.byType(NowPlayingToggle));
    await tester.pumpAndSettle();

    expect(presses, 1);
  });
}
