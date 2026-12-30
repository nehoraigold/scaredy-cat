import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/spoiler_free_preference.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/spoiler_free_row.dart';

import '../../fakes/held_read_preference_store.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../navigation/now_playing_harness.dart' show tapBar;
import '../settings/general_harness.dart';
import '../watch_movie.dart';
import 'next_scare_harness.dart';
import 'settings_screen_harness.dart';

const _frame = Duration(milliseconds: 16);

/// Pumps until nothing is animating, running [check] after every frame.
Future<void> _pumpEachFrame(WidgetTester tester, void Function() check) async {
  do {
    await tester.pump(_frame);
    check();
  } while (tester.hasRunningAnimations);
}

void _expectNoDescription() {
  for (final description in [doorSlams, ghostInMirror, somethingMoves]) {
    expect(find.text(description, skipOffstage: false), findsNothing);
  }
}

void _expectMajorDetails(WidgetTester tester, {required bool spoilerFree}) =>
    expectDetails(
      tester,
      icon: JumpScareType.major,
      description: spoilerFree ? null : ghostInMirror,
    );

/// Starts the timer at 0:00 while [stored] is still being read, checking
/// that no frame shows a description.
Future<(AppHarness, HeldReadPreferenceStore)> _startWhileReading(
  WidgetTester tester, {
  required bool stored,
}) async {
  final store = HeldReadPreferenceStore(SpoilerFreePreference.key);
  await store.writeBool(SpoilerFreePreference.key, value: stored);
  final movie = threeScares();
  final app = AppHarness([movie], preferenceStore: store);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  await openReadyScreen(tester);
  await tester.tap(find.text(ReadyScreen.startLabel));
  await _pumpEachFrame(tester, _expectNoDescription);
  app.clock.tickAt(seconds(10));
  await _pumpEachFrame(tester, _expectNoDescription);
  expectDetails(tester, icon: JumpScareType.minor, description: null);
  return (app, store);
}

void main() {
  testWidgets('#108 AC-24: flipping spoiler-free mid-movie changes only the '
      'description on the running timer', (tester) async {
    final app = await startTimerAt(tester, 28);
    await tickToSecond(tester, app, 40);
    _expectMajorDetails(tester, spoilerFree: false);
    final warned = app.alert.warned;
    expect(warned, hasLength(1));
    await app.systemBack(tester);
    await tapBarTab(tester, 'Settings');
    await openArea(tester, GeneralArea.title);

    for (final isOn in [true, false]) {
      await tapSpoilerFree(tester);
      await tapBar(tester);

      _expectMajorDetails(tester, spoilerFree: isOn);
      expect(find.text('Elapsed 0:00:40'), findsOneWidget);
      expect(app.clock.isRunning, isTrue);
      expect(app.alert.warned, warned);
      await app.systemBack(tester);
    }

    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(find.text(SpoilerFreeRow.title));
      await tester.pump(_frame);
    }
    await tester.pumpAndSettle();
    expect(spoilerFreeValue(tester), isTrue);
    await tapBar(tester);
    _expectMajorDetails(tester, spoilerFree: true);
  });

  testWidgets('#108 AC-25: with off stored, the description waits for the '
      'read, then shows on the open timer', (tester) async {
    final (app, store) = await _startWhileReading(tester, stored: false);

    store.release();
    await tester.pumpAndSettle();

    expectDetails(tester, icon: JumpScareType.minor, description: doorSlams);
    expect(app.clock.elapsed, seconds(10));
    expect(find.text('Elapsed 0:00:10'), findsOneWidget);
  });

  testWidgets('#108 AC-26: with on stored, no frame ever shows the '
      'description', (tester) async {
    final (_, store) = await _startWhileReading(tester, stored: true);

    store.release();
    await _pumpEachFrame(tester, _expectNoDescription);
    await tester.pumpAndSettle();

    _expectNoDescription();
    expectDetails(tester, icon: JumpScareType.minor, description: null);
  });
}
