import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import 'tab_edge_pull_harness.dart';
import 'tab_motion_harness.dart';
import 'tab_swipe_harness.dart';

/// Every opacity on screen, so a fade anywhere shows.
List<double> _opacities(WidgetTester tester) => [
  for (final widget in tester.allWidgets)
    if (widget is Opacity)
      widget.opacity
    else if (widget is FadeTransition)
      widget.opacity.value,
];

/// Pumps the app with the in-app Reduce motion setting at [choice] and goes
/// to [end]'s tab.
Future<void> _pumpChoosing(
  WidgetTester tester,
  TabEnd end, {
  required bool choice,
}) async {
  final store = InMemoryPreferenceStore({ReduceMotionPreference.key: choice});
  await AppHarness(SampleMovies.two, preferenceStore: store).pump(tester);
  await tester.pumpAndSettle();
  await goToEnd(tester, end);
}

/// Pulls past [end] and lets go: nothing moves or fades, and nothing is left
/// to animate.
Future<void> _expectStill(WidgetTester tester, TabEnd end) async {
  final before = _opacities(tester);

  final finger = await holdPull(tester, end);
  expect(screenLeft(tester, end.tab), 0);
  expect(_opacities(tester), before);
  await finger.up();
  await tester.pump();

  expectAtRestOn(tester, end.tab);
  expect(_opacities(tester), before);
  expect(await tester.pumpAndSettle(), 1, reason: 'no frames left');
}

void main() {
  for (final MapEntry(key: name, value: setting)
      in reduceMotionSettings.entries) {
    for (final end in TabEnd.values) {
      testWidgets('AC-16: with $name a pull on ${end.tab} moves and fades '
          'nothing', (tester) async {
        useReduceMotionSetting(tester, setting);
        await pumpAtEnd(tester, end);

        await _expectStill(tester, end);
      });

      testWidgets('AC-17: with Reduce motion off in the app, ${end.tab} pulls '
          'and returns despite $name', (tester) async {
        useReduceMotionSetting(tester, setting);
        await _pumpChoosing(tester, end, choice: false);

        final finger = await holdPull(tester, end);
        expect(pullAt(tester, end), isOffset(pullFor(200)));
        await finger.up();
        await tester.pumpAndSettle();
        expectAtRestOn(tester, end.tab);
      });
    }

    for (final (fraction, settlesOn) in [(0.4, 'Movies'), (0.6, 'Settings')]) {
      testWidgets('AC-18: with $name a pull reversed $fraction of a page past '
          'the end cuts to $settlesOn', (tester) async {
        useReduceMotionSetting(tester, setting);
        await pumpAtEnd(tester, TabEnd.movies);
        final finger = await holdPull(tester, TabEnd.movies);

        await dragDp(tester, finger, -200 - fraction * pageWidth(tester));
        expect(screenLeft(tester, 'Movies'), 0);
        await finger.up();
        await tester.pump();

        expectAtRestOn(tester, settlesOn);
      });
    }
  }

  for (final end in TabEnd.values) {
    // Only iOS, because this file runs on the normal test binding, which cuts
    // every animation while Android removes them. full_length_navigation_test
    // covers Android on the app's own animation limit.
    testWidgets('AC-17: with Reduce motion off in the app, the return on '
        '${end.tab} takes the move despite Reduce Motion (iOS)', (
      tester,
    ) async {
      useReduceMotionSetting(
        tester,
        const FakeAccessibilityFeatures(reduceMotion: true),
      );
      await _pumpChoosing(tester, end, choice: false);

      await releasePull(tester, end, halfMove);
      expect(
        pullAt(tester, end),
        isOffset(pullFor(200) * (1 - AppMotion.standard.transform(0.5))),
      );
      await tester.pump(halfMove);
      expectAtRestOn(tester, end.tab);
      await tester.pumpAndSettle();
    });

    testWidgets('AC-17: with Reduce motion on in the app, a pull on '
        '${end.tab} moves nothing', (tester) async {
      await _pumpChoosing(tester, end, choice: true);

      await _expectStill(tester, end);
    });
  }
}
