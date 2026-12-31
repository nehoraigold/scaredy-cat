import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback/playback_status.dart';
import 'package:scaredy_cat/domain/playback/scare_countdown.dart';
import 'package:scaredy_cat/ui/components/timer/scare_countdown_hero.dart';
import 'package:scaredy_cat/ui/formatting/playback/playback_phase_label.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../material_app_harness.dart';
import 'component_harness.dart';
import 'scare_countdown_hero_harness.dart';

const _next = PlaybackPhaseLabel.next;
const _now = PlaybackPhaseLabel.imminent;
const _noMore = PlaybackPhaseLabel.noMore;
const _heroLabel = '42 seconds to the next scare';

Future<void> _pumpHero(WidgetTester tester, ScareCountdown? countdown) =>
    pumpHero(tester, PlaybackStatus.playing, countdown);

Color? _colorOf(WidgetTester tester, String text) =>
    DefaultTextStyle.of(tester.element(find.text(text))).style.color;

ColorScheme _scheme(WidgetTester tester) =>
    appTheme(tester, find.byType(ScareCountdownHero)).colorScheme;

final _numberStyleFinder = find.descendant(
  of: find.byType(ScareCountdownHero),
  matching: find.byType(AnimatedDefaultTextStyle),
);

AnimatedDefaultTextStyle _numberStyle(WidgetTester tester) =>
    tester.widget(_numberStyleFinder);

void main() {
  testWidgets('AC-4: with no scare left only the label shows', (tester) async {
    await _pumpHero(tester, null);

    expect(find.text(_noMore), findsOneWidget);
    expect(_numberStyleFinder, findsNothing);
  });

  testWidgets('AC-7: the number reads in words and is not a live region', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpHero(tester, secondsToScare(42));

    expect(find.text('00:42'), findsOneWidget);
    expect(find.bySemanticsLabel('00:42'), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel(_heroLabel)),
      isSemantics(isLiveRegion: false),
    );
    semantics.dispose();
  });

  testWidgets('AC-10: 11 s and 10 s are normal, 9 s is the warning', (
    tester,
  ) async {
    for (final seconds in [11, 10]) {
      await _pumpHero(tester, secondsToScare(seconds));
      await tester.pumpAndSettle();
      expect(find.text(_next), findsOneWidget);
      expect(_colorOf(tester, '00:$seconds'), _scheme(tester).onSurface);
    }

    await _pumpHero(tester, secondsToScare(9));
    await tester.pumpAndSettle();

    expect(find.text(_now), findsOneWidget);
    expect(_colorOf(tester, '00:09'), _scheme(tester).error);
  });

  testWidgets('AC-11: the colour fades over 150 ms and then stops', (
    tester,
  ) async {
    await _pumpHero(tester, secondsToScare(10));
    expect(_numberStyle(tester).duration, AppMotion.fade);

    await _pumpHero(tester, secondsToScare(9));
    await tester.pump(const Duration(milliseconds: 75));
    expect(_colorOf(tester, '00:09'), isNot(_scheme(tester).error));

    await tester.pumpAndSettle();
    expect(_colorOf(tester, '00:09'), _scheme(tester).error);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('AC-11: with reduce motion the colour changes at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pumpHero(tester, secondsToScare(10));

    await _pumpHero(tester, secondsToScare(9));
    await tester.pump();

    expect(_numberStyle(tester).duration, Duration.zero);
    expect(_colorOf(tester, '00:09'), _scheme(tester).error);
  });

  testWidgets('AC-12: only the label line is a live region', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (countdown, label) in [
      (secondsToScare(9), PlaybackPhaseLabel.imminent),
      (null, PlaybackPhaseLabel.noMore),
    ]) {
      await _pumpHero(tester, countdown);
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(isLiveRegion: true),
      );
    }
    semantics.dispose();
  });

  testWidgets('AC-9: ScareCountdownHero', (tester) async {
    await expectRendersCleanly(
      tester,
      heroInReadout(PlaybackStatus.playing, null),
      find.text(PlaybackPhaseLabel.noMore),
    );
  });
}
