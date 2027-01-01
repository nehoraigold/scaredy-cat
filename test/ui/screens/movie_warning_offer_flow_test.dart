import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/warnings/warning_test_offer_dismissal.dart';
import 'package:scaredy_cat/application/warnings/warning_test_result_preference.dart';
import 'package:scaredy_cat/domain/warnings/background_warning_access.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen.dart';
import 'package:scaredy_cat/ui/screens/warning_test_screen/warning_test_actions.dart';

import '../../fakes/in_memory_preference_store.dart';
import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../find_back_button.dart';
import 'movie_warning_cards_harness.dart';
import 'warning_test_harness.dart';

typedef _Labels = WarningTestActions;

final _second = movieWithScaresAt('Second', [seconds(5)]);

Future<AppHarness> _openOffer(WidgetTester tester) => openWarnedMovie(
  tester,
  app: AppHarness([warnedMovie, _second]),
  backgroundAccess: BackgroundWarningAccess.allowed,
);

Future<void> _openTest(WidgetTester tester) =>
    tapAndSettle(tester, testWarningsButton);

/// Leaves the page and opens another movie's.
Future<void> _openSecond(WidgetTester tester, AppHarness app) async {
  await app.systemBack(tester);
  await app.openMovie(tester, _second.title);
}

/// Starts a new app run over the same stored values and opens the page.
Future<void> _restart(WidgetTester tester, AppHarness app) async {
  await app.remount(tester);
  await app.openMovie(tester, warnedMovie.title);
}

void main() {
  testWidgets('#524 AC-35: Test warnings opens one test over the movie page, '
      'and Back returns to the offer', (tester) async {
    await _openOffer(tester);
    await tester.ensureVisible(testWarningsButton);
    await tester.pumpAndSettle();

    await tester.tap(testWarningsButton);
    await tester.tap(testWarningsButton, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(testScreen, findsOneWidget);
    expect(find.text(WarningTestScreen.title), findsWidgets);

    // A second pushed test would still be on top after one Back.
    await tapAndSettle(tester, screenBackButton);
    expect(testScreen, findsNothing);
    expect(find.byType(MovieScreen), findsOneWidget);
    expect(offerCard, findsOneWidget);
  });

  for (final answer in [_Labels.yesLabel, _Labels.noLabel]) {
    testWidgets('#524 AC-36: after "$answer" and Done, no movie offers the '
        'test again', (tester) async {
      final app = await _openOffer(tester);
      await _openTest(tester);
      await reachQuestion(tester, app);

      await tapAction(tester, answer);
      await tapAction(tester, _Labels.doneLabel);

      expect(find.byType(MovieScreen), findsOneWidget);
      expect(warningCards, findsNothing);
      await _openSecond(tester, app);
      expect(warningCards, findsNothing);
      await _restart(tester, app);
      expect(warningCards, findsNothing);
    });
  }

  testWidgets('#524 AC-37: Not now hides the offer at once, on other movies '
      'and after a restart, and leaves the test untested', (tester) async {
    final app = await _openOffer(tester);
    await tester.ensureVisible(notNowButton);
    await tester.pumpAndSettle();

    await tester.tap(notNowButton);
    await tester.tap(notNowButton, warnIfMissed: false);
    await tester.pump();

    expect(offerCard, findsNothing);
    final store = app.preferenceStore;
    expect(await store.readBool(WarningTestOfferDismissal.key), isTrue);
    expect(store.containsKey(WarningTestResultPreference.key), isFalse);
    await tester.pumpAndSettle();
    await _openSecond(tester, app);
    expect(offerCard, findsNothing);
    await _restart(tester, app);
    expect(offerCard, findsNothing);
  });

  testWidgets('#524 AC-37: a failed Not now save hides the offer quietly '
      'until a restart', (tester) async {
    final app = await _openOffer(tester);
    app.preferenceStore.failWrites = true;

    await tapAndSettle(tester, notNowButton);

    expect(offerCard, findsNothing);
    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsNothing);
    await _openSecond(tester, app);
    expect(offerCard, findsNothing);
    app.preferenceStore.failWrites = false;
    await _restart(tester, app);
    expect(offerCard, findsOneWidget);
  });

  // The literal keys and values an earlier version stored.
  for (final saved in [
    {'warning_test_offer_dismissed': true},
    {'warning_test_result': 'feltOnPhone'},
    {'warning_test_result': 'feltOnWatch'},
    {'warning_test_result': 'notFelt'},
  ]) {
    testWidgets('#524 AC-38: with $saved stored, no offer shows', (
      tester,
    ) async {
      await openWarnedMovie(
        tester,
        app: AppHarness([
          warnedMovie,
        ], preferenceStore: InMemoryPreferenceStore(saved)),
        backgroundAccess: BackgroundWarningAccess.allowed,
      );

      expect(warningCards, findsNothing);
    });
  }

  testWidgets('#188 E-4: leaving a sent test unanswered keeps the offer', (
    tester,
  ) async {
    final app = await _openOffer(tester);
    await _openTest(tester);
    await sendTest(tester);

    await app.systemBack(tester);

    expect(offerCard, findsOneWidget);
  });

  testWidgets('#188 E-5: a failed answer save keeps the offer', (tester) async {
    final app = await _openOffer(tester);
    await _openTest(tester);
    await reachQuestion(tester, app);
    app.preferenceStore.failWrites = true;

    await tapAction(tester, _Labels.yesLabel);
    await tapAction(tester, _Labels.doneLabel);

    expect(offerCard, findsOneWidget);
  });
}
