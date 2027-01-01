import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/application/walkthrough/walkthrough_step.dart';
import 'package:scaredy_cat/ui/settings/general_area.dart';
import 'package:scaredy_cat/ui/settings/settings_save_error_card.dart';

import '../app_harness.dart';
import '../settings/display_motion_harness.dart' show shippedMenu;
import '../settings/general_harness.dart';
import 'movie_page_harness.dart';
import 'settings_screen_harness.dart';
import 'walkthrough_harness.dart';

const _step = WalkthroughStep.spoilerFree;

final _errorCard = find.text(SettingsSaveErrorCard.message.text);

/// The shipped app with Spoiler-free saved as [stored], null for never.
AppHarness _app({bool? stored}) =>
    AppHarness([mixedMovie], preferenceStore: spoilerFreeStore(stored))
      ..settingsMenu = shippedMenu;

/// Opens step 3 with the switch on, then fails to turn it off.
Future<AppHarness> _pumpFailedSave(WidgetTester tester) async {
  final app = await pumpWalkthrough(tester, app: _app(), step: _step);
  app.preferenceStore.failWrites = true;
  await tapSpoilerFree(tester);
  return app;
}

void main() {
  for (final (stored, isOn) in [(null, true), (false, false)]) {
    testWidgets('#547 AC-18: with $stored saved, the switch is '
        '${isOn ? 'on' : 'off'}', (tester) async {
      await pumpWalkthrough(
        tester,
        app: _app(stored: stored),
        step: _step,
      );

      expect(spoilerFreeValue(tester), isOn);
    });
  }

  testWidgets('#547 AC-19: turning it off is saved, applies at once '
      'everywhere, and confirms one tap', (tester) async {
    final app = await pumpWalkthrough(tester, app: _app(), step: _step);

    await tapSpoilerFree(tester);
    expect(spoilerFreeValue(tester), isFalse);
    expect(app.tapFeedback.tapCount, 1);
    expect(
      await app.preferenceStore.readBool(SpoilerFreePreference.key),
      isFalse,
    );

    await tapAndSettle(tester, doneButton);
    await openArea(tester, GeneralArea.title);
    expect(spoilerFreeValue(tester), isFalse);
    await app.systemBack(tester);
    await tapBarTab(tester, 'Movies');
    await app.openMovie(tester, mixedMovie.title);
    expectFullLook();

    await app.unmount(tester);
    await pumpWalkthrough(
      tester,
      app: AppHarness(const [], preferenceStore: app.preferenceStore),
      step: _step,
    );
    expect(spoilerFreeValue(tester), isFalse);
  });

  testWidgets('#547 AC-20: a failed save shows the error above the switch and '
      'puts it back, and Done still closes', (tester) async {
    await _pumpFailedSave(tester);

    expect(tester.takeException(), isNull);
    expect(spoilerFreeValue(tester), isTrue);
    expect(_errorCard, findsOneWidget);
    expect(
      tester.getBottomLeft(_errorCard).dy,
      lessThan(tester.getTopLeft(spoilerFreeSwitch).dy),
    );

    await tapAndSettle(tester, doneButton);
    expectBackOnSettings();
  });

  testWidgets('#547 AC-21: the next good save clears the error', (
    tester,
  ) async {
    final app = await _pumpFailedSave(tester);
    app.preferenceStore.failWrites = false;

    await tapSpoilerFree(tester);

    expect(spoilerFreeValue(tester), isFalse);
    expect(_errorCard, findsNothing);
    expect(
      await app.preferenceStore.readBool(SpoilerFreePreference.key),
      isFalse,
    );
  });

  testWidgets('#547 AC-22: a save that failed in General doesn\'t show in the '
      'walkthrough', (tester) async {
    final app = await pumpGeneral(tester);
    app.preferenceStore.failWrites = true;
    await tapSpoilerFree(tester);
    expect(_errorCard, findsOneWidget);
    await app.systemBack(tester);

    await openWalkthrough(tester);
    await goOnTo(tester, _step);

    expect(_errorCard, findsNothing);
  });

  testWidgets('#547 AC-22: a save that failed in an earlier visit doesn\'t '
      'show in the next', (tester) async {
    await _pumpFailedSave(tester);
    expect(_errorCard, findsOneWidget);
    await tapAndSettle(tester, doneButton);

    await openWalkthrough(tester);
    await goOnTo(tester, _step);

    expect(_errorCard, findsNothing);
  });
}
