import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/settings/reduce_motion_preference.dart';
import 'package:scaredy_cat/domain/movies/movie.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/theme/app_motion.dart';

import '../../fakes/reduce_motion_settings.dart';
import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import '../find_back_button.dart';
import '../navigation/screen_slide_harness.dart' show slideOpacity;
import '../navigation/tab_motion_harness.dart';
import '../navigation/tab_slide_harness.dart';
import '../navigation/tab_swipe_harness.dart';
import '../screens/about_screen_harness.dart';
import 'display_motion_harness.dart';

/// Where a moving part was at each quarter of its designed time, from the
/// frame that started the move to the designed end. Null once it was gone.
typedef MotionSamples = List<double?>;

/// Android's "Remove animations".
void removeAnimations(WidgetTester tester) => useReduceMotionSetting(
  tester,
  const FakeAccessibilityFeatures(disableAnimations: true),
);

/// Pumps [app] with the shipped Settings and the Reduce motion choice saved as
/// [choice], null for Auto, and lets it settle on Movies.
Future<AppHarness> pumpChoosing(
  WidgetTester tester, {
  required bool? choice,
  AppHarness? app,
  List<Movie>? movies,
}) async {
  final harness = app ?? AppHarness(movies ?? SampleMovies.two);
  harness.settingsMenu = shippedMenu;
  if (choice != null) {
    await harness.preferenceStore.writeBool(
      ReduceMotionPreference.key,
      value: choice,
    );
  }
  await harness.pump(tester);
  await tester.pumpAndSettle();
  return harness;
}

/// Reads [value] at each quarter of [length], from the current frame on, which
/// must be the one that started the move. Then lets the app settle.
Future<MotionSamples> sampleMotion(
  WidgetTester tester,
  Duration length,
  double? Function() value,
) async {
  final samples = [value()];
  for (var quarter = 1; quarter <= 4; quarter++) {
    await tester.pump(length ~/ 4);
    samples.add(value());
  }
  await tester.pumpAndSettle();
  return samples;
}

/// The move is still under way at half its designed time.
void expectUnderWayAtHalf(MotionSamples samples, {String? reason}) {
  final [start!, _, half!, _, end!] = samples;
  expect(half, isNot(closeTo(start, 1e-6)), reason: reason);
  expect(isBetween(half, start, end), isTrue, reason: '$reason: $samples');
}

/// Runs [play], which pumps the app and gives each move's samples by name,
/// first with the phone's animations on and then with them removed. Both runs
/// must give the same samples, and every move must be [checked].
void testFullLength(
  String description,
  Future<Map<String, MotionSamples>> Function(WidgetTester tester) play, {
  void Function(MotionSamples samples, {String? reason}) checked =
      expectUnderWayAtHalf,
}) => testWidgets(description, (tester) async {
  final designed = await play(tester);
  await tester.pumpWidget(const SizedBox());
  removeAnimations(tester);
  final actual = await play(tester);

  for (final MapEntry(key: move, value: samples) in designed.entries) {
    checked(samples, reason: move);
    for (final (quarter, sample) in samples.indexed) {
      expect(
        actual[move]![quarter],
        sample == null ? isNull : closeTo(sample, 1e-6),
        reason: '$move at quarter $quarter',
      );
    }
  }
});

final aboutScreen = find.byType(AboutScreen);

double _positionOf(String tab) => tabScreens.keys.toList().indexOf(tab) * 1.0;

/// Taps [tab], the one not shown: the pages and the pill slide there over the
/// designed time.
Future<void> expectTabSlides(WidgetTester tester, String tab) async {
  final to = _positionOf(tab);
  await startSwitchTo(tester, tab);
  for (var quarter = 1; quarter < 4; quarter++) {
    await tester.pump(AppMotion.move ~/ 4);
    expectSlidAt(
      tester,
      slidePosition(AppMotion.move ~/ 4 * quarter, from: 1 - to, to: to),
    );
  }
  await tester.pump(AppMotion.move ~/ 4);
  expectAtRestOn(tester, tab);
  await tester.pumpAndSettle();
}

/// Taps [tab], the one not shown: it's in place in the first frame.
Future<void> expectTabCuts(WidgetTester tester, String tab) async {
  await startSwitchTo(tester, tab);
  expectAtRestOn(tester, tab);
  await tester.pumpAndSettle();
}

/// From Settings, opens and closes About: each is done in the first frame.
Future<void> expectAboutCuts(WidgetTester tester) async {
  await tester.tap(aboutMenuRow);
  await tester.pump();
  expect(tester.getTopLeft(aboutScreen).dx, 0);
  expect(slideOpacity(tester, aboutScreen), 1);
  await tester.pumpAndSettle();

  await tester.tap(screenBackButton);
  await tester.pump();
  expect(aboutScreen, findsNothing);
  await tester.pumpAndSettle();
}
