import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/application/settings/spoiler_free_preference.dart';
import 'package:scaredy_cat/ui/screens/settings_area_screen/settings_save_error_card.dart';

import '../app_harness.dart';
import '../screens/movie_page_harness.dart';
import '../screens/settings_screen_harness.dart';
import 'general_harness.dart';

final _errorCard = find.text(SettingsSaveErrorCard.message.text);

/// From General, goes back to the menu and on to [mixedMovie]'s page.
Future<void> _goToMovie(WidgetTester tester, AppHarness app) async {
  await app.systemBack(tester);
  await tapBarTab(tester, 'Movies');
  await app.openMovie(tester, mixedMovie.title);
}

void main() {
  testWidgets('#422 AC-12: a failed save turns it back off, says so and '
      'hides nothing', (tester) async {
    final app = await pumpGeneral(tester, stored: false, movies: [mixedMovie]);
    app.preferenceStore.failWrites = true;

    await tapSpoilerFree(tester);
    expect(spoilerFreeValue(tester), isFalse);
    expect(_errorCard, findsOneWidget);

    await _goToMovie(tester, app);
    expectFullLook();
    await app.systemBack(tester);
    await tapBarTab(tester, 'Settings');
    expect(generalSummary(tester), isNull);
  });

  testWidgets('#523 AC-12: on a fresh install, a failed save turns it back '
      'on, says so, still hides and saves nothing', (tester) async {
    final app = await pumpGeneral(tester, movies: [mixedMovie]);
    app.preferenceStore.failWrites = true;

    await tapSpoilerFree(tester);
    expect(spoilerFreeValue(tester), isTrue);
    expect(_errorCard, findsOneWidget);

    await _goToMovie(tester, app);
    expectSpoilerFreeLook();
    await app.systemBack(tester);
    await tapBarTab(tester, 'Settings');
    expect(generalSummary(tester), 'Spoiler-free');
    expect(app.preferenceStore.containsKey(SpoilerFreePreference.key), isFalse);
  });

  testWidgets('#422 AC-13: a failed save turns it back on, still hides, and '
      'the next good save clears the error', (tester) async {
    final app = await pumpGeneral(tester, stored: true, movies: [mixedMovie]);
    app.preferenceStore.failWrites = true;

    await tapSpoilerFree(tester);
    expect(spoilerFreeValue(tester), isTrue);
    expect(_errorCard, findsOneWidget);

    app.preferenceStore.failWrites = false;
    await tapSpoilerFree(tester);
    expect(spoilerFreeValue(tester), isFalse);
    expect(_errorCard, findsNothing);
  });

  testWidgets('#422 AC-13: after a failed save, the Movie page still hides '
      'everything', (tester) async {
    final app = await pumpGeneral(tester, stored: true, movies: [mixedMovie]);
    app.preferenceStore.failWrites = true;
    await tapSpoilerFree(tester);

    await _goToMovie(tester, app);

    expectSpoilerFreeLook();
  });
}
