import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';
import 'package:scaredy_cat/ui/screens/settings_screen.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../components/skip_button_finders.dart';
import '../settings/display_motion_harness.dart' show shippedMenu;
import '../timer_harness.dart';
import '../watch_movie.dart';
import 'end_movie_harness.dart';
import 'settings_screen_harness.dart';
import 'skip_arrows_harness.dart';
import 'step_picker_harness.dart';

/// Opens [title] from Movies and starts its timer at 1:30.
Future<void> _watch(WidgetTester tester, AppHarness app, String title) async {
  await app.openMovie(tester, title);
  await watchMovie(tester);
  await tickTo(tester, app, seconds(90));
}

/// Ends the running movie, which returns to Movies.
Future<void> _end(WidgetTester tester) async {
  await openEndSheet(tester);
  await tester.tap(confirmEnd);
  await tester.pumpAndSettle();
}

Future<AppHarness> _start(WidgetTester tester) async {
  final app = AppHarness([withRuntime, noRuntime])..settingsMenu = shippedMenu;
  await app.pump(tester);
  return app;
}

Future<void> _expectMovesBy30(WidgetTester tester, AppHarness app) async {
  await tester.tap(skipBack);
  await tester.pumpAndSettle();
  expect(app.clock.elapsed, seconds(60));
}

void main() {
  testWidgets('#403 AC-16: both numbers stay for the next movie and after a '
      'restart', (tester) async {
    final app = await _start(tester);
    await _watch(tester, app, withRuntime.title);
    await pickStep(tester, skipBack, 30);
    await pickStep(tester, skipForward, 15);
    await _end(tester);

    await _watch(tester, app, noRuntime.title);
    expect(skipNumbers(tester), ['30', '15']);
    await _expectMovesBy30(tester, app);
    await _end(tester);

    await app.remount(tester);
    await _watch(tester, app, withRuntime.title);
    expect(skipNumbers(tester), ['30', '15']);
    await _expectMovesBy30(tester, app);
    await tester.tap(skipForward);
    await tester.pumpAndSettle();
    expect(app.clock.elapsed, seconds(75));
  });

  testWidgets('#403 AC-17: a number that fails to save stays until the app '
      'restarts, with no message', (tester) async {
    final app = await _start(tester);
    await storeSteps(app, back: 15);
    await app.remount(tester);
    await _watch(tester, app, withRuntime.title);
    expect(skipNumbers(tester), ['15', '5']);

    app.preferenceStore.failWrites = true;
    await pickStep(tester, skipBack, 30);
    expect(tester.takeException(), isNull);
    expect(skipNumbers(tester), ['30', '5']);
    await _expectMovesBy30(tester, app);
    app.preferenceStore.failWrites = false;
    await _end(tester);
    expect(saveStatusOf(tester).hasFailed, isFalse);

    await _watch(tester, app, noRuntime.title);
    expect(skipNumbers(tester), ['30', '5']);
    await _end(tester);
    await tapBarTab(tester, SettingsScreen.heading);
    await openArea(tester, GeneralArea.title);
    expect(find.text(SettingsSaveErrorCard.message.text), findsNothing);

    await app.remount(tester);
    await _watch(tester, app, withRuntime.title);
    expect(skipNumbers(tester), ['15', '5']);
  });
}
