import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/playback/back_skip_preference.dart';
import 'package:scaredy_cat/application/playback/forward_skip_preference.dart';
import 'package:scaredy_cat/ui/screens/ready_screen.dart';

import '../fakes/read_recording_preference_store.dart';
import '../ui/app_harness.dart';
import '../ui/screens/skip_arrows_harness.dart';
import '../ui/screens/step_picker_harness.dart';
import '../ui/watch_movie.dart';
import 'restoring_app.dart';

/// Starts the timer and returns the arrows' numbers on its first frame.
Future<List<String>> _firstNumbers(WidgetTester tester, AppHarness app) async {
  await app.pump(tester);
  await app.openMovie(tester, withRuntime.title);
  await openReadyScreen(tester);
  await tester.tap(find.text(ReadyScreen.startLabel));
  await tester.pump();
  final numbers = skipNumbers(tester);
  await tester.pumpAndSettle();
  expect(skipNumbers(tester), numbers);
  return numbers;
}

void main() {
  testWidgets('#403 AC-18: both amounts are read at startup, before any movie '
      'is opened', (tester) async {
    final store = ReadRecordingPreferenceStore();

    await AppHarness([withRuntime], preferenceStore: store).pump(tester);

    expect(
      store.readKeys,
      containsAll([BackSkipPreference.key, ForwardSkipPreference.key]),
    );
  });

  testWidgets("#403 AC-18: the timer's first frame shows the saved numbers", (
    tester,
  ) async {
    final app = AppHarness([withRuntime]);
    await storeSteps(app, back: 30, forward: 15);

    expect(await _firstNumbers(tester, app), ['30', '15']);
  });

  testWidgets('#403 AC-18: the first frame shows 5 with nothing saved', (
    tester,
  ) async {
    expect(await _firstNumbers(tester, AppHarness([withRuntime])), ['5', '5']);
  });

  testWidgets('#403 AC-18: an amount that fails to load is 5', (tester) async {
    final app = AppHarness([withRuntime]);
    await storeSteps(app, back: 30, forward: 15);
    app.preferenceStore.failingReads.add(BackSkipPreference.key);

    expect(await _firstNumbers(tester, app), ['5', '15']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('#403 AC-18: a restored timer opens on the saved numbers', (
    tester,
  ) async {
    final app = RestoringApp();
    await storeSteps(app.harness, back: 30, forward: 15);
    await app.save();

    await app.launch(tester);
    while (timer.evaluate().isEmpty) {
      await tester.pump();
    }

    expect(skipNumbers(tester), ['30', '15']);
    await tester.pumpAndSettle();
  });
}
